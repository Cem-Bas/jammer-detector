/**
 * Jammer Detector - Dual-band RF Jammer Detection for Flipper Zero
 *
 * Sub-GHz: Scans 315/390/433/868/915 MHz via CC1101 internal radio
 * WiFi:    Scans 2.4GHz channels via ESP32 WiFi dev board (UART)
 *
 * Controls:
 *   Left/Right  - Switch tabs (Sub-GHz / WiFi)
 *   Up/Down     - Adjust detection threshold
 *   OK          - Start/Stop scanning
 *   Back        - Exit
 */

#include <furi.h>
#include <furi_hal.h>
#include <furi_hal_serial.h>
#include <furi_hal_serial_control.h>
#include <gui/gui.h>
#include <gui/elements.h>
#include <input/input.h>
#include <notification/notification.h>
#include <notification/notification_messages.h>
#include <expansion/expansion.h>
#include <lib/subghz/devices/devices.h>
#include <applications/drivers/subghz/cc1101_ext/cc1101_ext_interconnect.h>
#include <lib/subghz/devices/cc1101_int/cc1101_int_interconnect.h>
#include <applications/services/bt/bt_service/bt.h>
#include <targets/f7/ble_glue/profiles/serial_profile.h>

#include <stdlib.h>
#include <stdio.h>
#include <string.h>

#define TAG "JammerDetector"

// ── Sub-GHz Configuration ──────────────────────────────────────

#define SUBGHZ_NUM_BANDS     5
#define RSSI_SAMPLES         16
#define SCAN_SETTLE_MS       10
#define SCAN_CYCLE_DELAY_MS  40
#define SUBGHZ_DEFAULT_THR   -45.0f
#define THRESHOLD_STEP       5.0f
#define THRESHOLD_MIN        -85.0f
#define THRESHOLD_MAX        -10.0f
#define JAM_TRIGGER_COUNT    3
#define RSSI_FLOOR           -95.0f
#define RSSI_CEIL            -20.0f

// ── WiFi Configuration ─────────────────────────────────────────

#define WIFI_NUM_CHANNELS    3    // Monitor channels 1, 6, 11
#define WIFI_UART_BAUD       115200
#define WIFI_RX_BUF_SIZE     512
#define WIFI_SCAN_INTERVAL   3000 // ms between scan commands
#define WIFI_DEFAULT_THR     -40.0f
#define WIFI_AP_LOSS_THR     2    // If AP count drops by this much, flag
#define WIFI_DEAUTH_KEYWORD  "deauth"
#define WIFI_RSSI_KEYWORD    "RSSI"

// ── BLE Configuration ────────────────────────────────────────
#define BLE_TX_BUF_SIZE      486
#define BLE_RX_BUF_SIZE      64
#define BLE_SEND_INTERVAL_MS 500

// ── UI Layout ──────────────────────────────────────────────────

#define SCREEN_W             128
#define SCREEN_H             64
#define HEADER_H             11
#define BAND_H               9
#define BAR_X                38
#define BAR_W                44
#define BAR_H                5
#define RSSI_VAL_X           85
#define JAM_X                116

// ── Types ──────────────────────────────────────────────────────

typedef enum {
    TabSubGhz = 0,
    TabWifi,
    TabCount,
} Tab;

typedef struct {
    uint32_t frequency;
    const char* label;
    float rssi;
    float rssi_avg;
    float peak_rssi;
    bool jammed;
    uint8_t jam_streak;
    float samples[RSSI_SAMPLES];
    uint8_t sample_idx;
    uint8_t sample_count;
} SubGhzBand;

typedef struct {
    uint8_t channel;
    int8_t noise_floor;
    uint8_t ap_count;
    uint8_t prev_ap_count;
    bool jammed;
} WifiChannel;

typedef struct {
    // System
    Gui* gui;
    ViewPort* view_port;
    FuriMessageQueue* queue;
    FuriThread* scan_thread;
    FuriMutex* mutex;
    NotificationApp* notif;
    Expansion* expansion;

    // Sub-GHz state
    SubGhzBand bands[SUBGHZ_NUM_BANDS];
    const SubGhzDevice* radio;
    float subghz_threshold;
    uint8_t subghz_jammed_count;

    // WiFi state
    WifiChannel wifi_channels[WIFI_NUM_CHANNELS];
    FuriHalSerialHandle* serial;
    uint8_t wifi_rx_buf[WIFI_RX_BUF_SIZE];
    volatile uint16_t wifi_rx_len;
    float wifi_threshold;
    bool wifi_board_connected;
    uint8_t wifi_jammed_count;
    uint32_t wifi_deauth_count;
    uint16_t wifi_total_aps;

    // BLE state
    Bt* bt;
    FuriHalBleProfileBase* ble_profile;
    bool ble_connected;
    char ble_tx_buf[BLE_TX_BUF_SIZE];
    uint8_t ble_rx_buf[BLE_RX_BUF_SIZE];
    volatile uint16_t ble_rx_len;
    uint32_t ble_last_tx_tick;

    // Shared state
    Tab active_tab;
    bool scanning;
    bool running;
    uint32_t scan_count;
} App;

// ── Frequency Table ────────────────────────────────────────────

static const struct {
    uint32_t freq;
    const char* label;
} FREQ_TABLE[SUBGHZ_NUM_BANDS] = {
    {315000000, "315.0"},  // US: car remotes, garage doors
    {390000000, "390.0"},  // Car key fobs
    {433920000, "433.9"},  // EU/US: remotes, sensors, IoT
    {868350000, "868.3"},  // EU: alarms, smart home
    {915000000, "915.0"},  // US: ISM band, LoRa
};

static const uint8_t WIFI_CH_LIST[WIFI_NUM_CHANNELS] = {1, 6, 11};

// ── Sub-GHz Scanning ───────────────────────────────────────────

static void subghz_band_add_sample(SubGhzBand* band, float rssi) {
    band->samples[band->sample_idx] = rssi;
    band->sample_idx = (band->sample_idx + 1) % RSSI_SAMPLES;
    if(band->sample_count < RSSI_SAMPLES) band->sample_count++;

    float sum = 0;
    for(uint8_t i = 0; i < band->sample_count; i++) {
        sum += band->samples[i];
    }
    band->rssi_avg = sum / band->sample_count;

    if(rssi > band->peak_rssi) {
        band->peak_rssi = rssi;
    }
}

static void subghz_scan_cycle(App* app) {
    if(!app->radio) return;
    uint8_t jammed = 0;

    for(uint8_t i = 0; i < SUBGHZ_NUM_BANDS && app->running && app->scanning; i++) {
        // Tune and receive
        subghz_devices_idle(app->radio);
        subghz_devices_set_frequency(app->radio, app->bands[i].frequency);
        subghz_devices_set_rx(app->radio);

        furi_delay_ms(SCAN_SETTLE_MS);

        float rssi = subghz_devices_get_rssi(app->radio);

        // Update state under lock
        furi_mutex_acquire(app->mutex, FuriWaitForever);

        SubGhzBand* band = &app->bands[i];
        band->rssi = rssi;
        subghz_band_add_sample(band, rssi);

        if(band->rssi_avg > app->subghz_threshold) {
            band->jam_streak++;
            if(band->jam_streak >= JAM_TRIGGER_COUNT) {
                band->jammed = true;
                jammed++;
            }
        } else {
            band->jam_streak = 0;
            band->jammed = false;
        }

        furi_mutex_release(app->mutex);
    }

    subghz_devices_idle(app->radio);

    furi_mutex_acquire(app->mutex, FuriWaitForever);
    app->subghz_jammed_count = jammed;
    furi_mutex_release(app->mutex);
}

// ── WiFi UART Handling ─────────────────────────────────────────

static void wifi_rx_callback(
    FuriHalSerialHandle* handle,
    FuriHalSerialRxEvent event,
    void* context) {
    App* app = context;

    if(event & FuriHalSerialRxEventData) {
        while(furi_hal_serial_async_rx_available(handle)) {
            uint8_t byte = furi_hal_serial_async_rx(handle);
            if(app->wifi_rx_len < WIFI_RX_BUF_SIZE - 1) {
                app->wifi_rx_buf[app->wifi_rx_len++] = byte;
            }
        }
    }
}

static void wifi_parse_scan_results(App* app) {
    // Null-terminate the buffer
    app->wifi_rx_buf[app->wifi_rx_len] = '\0';
    const char* buf = (const char*)app->wifi_rx_buf;

    // Reset channel counts
    for(uint8_t i = 0; i < WIFI_NUM_CHANNELS; i++) {
        app->wifi_channels[i].prev_ap_count = app->wifi_channels[i].ap_count;
        app->wifi_channels[i].ap_count = 0;
        app->wifi_channels[i].noise_floor = -90;
    }

    uint16_t total_aps = 0;
    uint32_t deauth = 0;

    // Parse line by line
    const char* line = buf;
    while(line && *line) {
        const char* next = strchr(line, '\n');

        // Check for deauth mentions
        if(strstr(line, "deauth") || strstr(line, "Deauth") || strstr(line, "DEAUTH")) {
            deauth++;
        }

        // Try to extract channel and RSSI from scan output
        // Marauder format varies, look for common patterns:
        //   SSID: Name (CH: 6, RSSI: -45)
        //   or: Name,-45,6
        //   or: [Ch:6] RSSI:-45

        // Look for channel number after "ch" or "CH" or ","
        const char* ch_ptr = strstr(line, "Ch:");
        if(!ch_ptr) ch_ptr = strstr(line, "CH:");
        if(!ch_ptr) ch_ptr = strstr(line, "ch:");
        if(!ch_ptr) ch_ptr = strstr(line, "ch=");

        int channel = 0;
        int rssi_val = -90;

        if(ch_ptr) {
            ch_ptr += 3;
            while(*ch_ptr == ' ') ch_ptr++;
            channel = atoi(ch_ptr);
        }

        // Look for RSSI value (negative number)
        const char* rssi_ptr = strstr(line, "RSSI:");
        if(!rssi_ptr) rssi_ptr = strstr(line, "rssi:");
        if(!rssi_ptr) rssi_ptr = strstr(line, "RSSI=");

        if(rssi_ptr) {
            rssi_ptr += 5;
            while(*rssi_ptr == ' ') rssi_ptr++;
            rssi_val = atoi(rssi_ptr);
        } else {
            // Try finding a negative number (RSSI) in comma-separated format
            const char* comma = line;
            int comma_count = 0;
            while(*comma && (next == NULL || comma < next)) {
                if(*comma == ',') {
                    comma_count++;
                    if(comma_count == 1 || comma_count == 2) {
                        int val = atoi(comma + 1);
                        if(val < 0 && val > -120) {
                            rssi_val = val;
                        } else if(val > 0 && val <= 14 && channel == 0) {
                            channel = val;
                        }
                    }
                }
                comma++;
            }
        }

        // Map to our monitored channels
        if(channel > 0) {
            total_aps++;
            for(uint8_t i = 0; i < WIFI_NUM_CHANNELS; i++) {
                // Map nearby channels to our 3 monitored ones
                int diff = abs(channel - WIFI_CH_LIST[i]);
                if(diff <= 2) {
                    app->wifi_channels[i].ap_count++;
                    if(rssi_val > app->wifi_channels[i].noise_floor) {
                        app->wifi_channels[i].noise_floor = rssi_val;
                    }
                    break;
                }
            }
        }

        line = next ? next + 1 : NULL;
    }

    // Detect WiFi jamming: sudden AP loss or deauth flood
    uint8_t jammed = 0;
    for(uint8_t i = 0; i < WIFI_NUM_CHANNELS; i++) {
        WifiChannel* ch = &app->wifi_channels[i];
        bool ap_lost = (ch->prev_ap_count > WIFI_AP_LOSS_THR) &&
                       (ch->ap_count == 0);
        bool noise_high = (ch->noise_floor > (int8_t)app->wifi_threshold);

        ch->jammed = ap_lost || noise_high;
        if(ch->jammed) jammed++;
    }

    app->wifi_jammed_count = jammed;
    app->wifi_deauth_count += deauth;
    app->wifi_total_aps = total_aps;

    // If we got any data, board is connected
    if(app->wifi_rx_len > 0) {
        app->wifi_board_connected = true;
    }
}

static void wifi_send_scan_command(App* app) {
    if(!app->serial) return;

    // Send Marauder scan command
    const char* cmd = "scanap\n";
    furi_hal_serial_tx(app->serial, (const uint8_t*)cmd, strlen(cmd));
    furi_hal_serial_tx_wait_complete(app->serial);
}

static void wifi_send_stop_command(App* app) {
    if(!app->serial) return;

    const char* cmd = "stopscan\n";
    furi_hal_serial_tx(app->serial, (const uint8_t*)cmd, strlen(cmd));
    furi_hal_serial_tx_wait_complete(app->serial);
}

// ── BLE Serial ──────────────────────────────────────────────────

static void ble_status_callback(BtStatus status, void* ctx) {
    App* app = ctx;
    app->ble_connected = (status == BtStatusConnected);
    FURI_LOG_I(TAG, "BLE status: %d", status);
}

static void ble_format_scan_data(App* app) {
    // Must be called with mutex held
    int pos = 0;
    int rem = BLE_TX_BUF_SIZE;

    // Opening + timestamp
    int n = snprintf(app->ble_tx_buf + pos, rem, "{\"t\":%lu,\"sg\":[",
                     (unsigned long)furi_get_tick());
    pos += n; rem -= n;

    // Sub-GHz bands
    for(uint8_t i = 0; i < SUBGHZ_NUM_BANDS && rem > 60; i++) {
        SubGhzBand* b = &app->bands[i];
        n = snprintf(app->ble_tx_buf + pos, rem,
            "%s{\"f\":%lu,\"r\":%d,\"a\":%d,\"p\":%d,\"j\":%d}",
            i > 0 ? "," : "",
            (unsigned long)(b->frequency / 1000000),
            (int)b->rssi, (int)b->rssi_avg, (int)b->peak_rssi,
            b->jammed ? 1 : 0);
        pos += n; rem -= n;
    }

    // WiFi channels
    n = snprintf(app->ble_tx_buf + pos, rem, "],\"wf\":[");
    pos += n; rem -= n;

    for(uint8_t i = 0; i < WIFI_NUM_CHANNELS && rem > 40; i++) {
        WifiChannel* ch = &app->wifi_channels[i];
        n = snprintf(app->ble_tx_buf + pos, rem,
            "%s{\"c\":%d,\"n\":%d,\"a\":%d,\"j\":%d}",
            i > 0 ? "," : "",
            ch->channel, ch->noise_floor, ch->ap_count,
            ch->jammed ? 1 : 0);
        pos += n; rem -= n;
    }

    // Footer fields
    n = snprintf(app->ble_tx_buf + pos, rem,
        "],\"d\":%lu,\"ta\":%d,\"st\":%d,\"wt\":%d}\n",
        (unsigned long)app->wifi_deauth_count,
        app->wifi_total_aps,
        (int)app->subghz_threshold,
        (int)app->wifi_threshold);
    pos += n;
    (void)pos;
}

static void ble_send_scan_data(App* app) {
    if(!app->ble_connected || !app->ble_profile) return;

    furi_mutex_acquire(app->mutex, FuriWaitForever);
    ble_format_scan_data(app);
    uint16_t len = strlen(app->ble_tx_buf);
    furi_mutex_release(app->mutex);

    if(len > 0 && len < BLE_TX_BUF_SIZE) {
        ble_profile_serial_tx(app->ble_profile, (uint8_t*)app->ble_tx_buf, len);
    }
}

static void ble_process_command(App* app, const char* cmd, uint16_t len) {
    if(len == 0) return;

    furi_mutex_acquire(app->mutex, FuriWaitForever);

    switch(cmd[0]) {
    case 'S': // Start scan
        app->scanning = true;
        FURI_LOG_I(TAG, "BLE cmd: start scan");
        break;
    case 'P': // Pause scan
        app->scanning = false;
        if(app->serial) {
            wifi_send_stop_command(app);
        }
        FURI_LOG_I(TAG, "BLE cmd: pause scan");
        break;
    case 'T': // Set SubGHz threshold, e.g. "T:-45"
        if(len > 2 && cmd[1] == ':') {
            float val = (float)atoi(cmd + 2);
            if(val >= THRESHOLD_MIN && val <= THRESHOLD_MAX) {
                app->subghz_threshold = val;
                FURI_LOG_I(TAG, "BLE cmd: subghz thr=%d", (int)val);
            }
        }
        break;
    case 'W': // Set WiFi threshold, e.g. "W:-40"
        if(len > 2 && cmd[1] == ':') {
            float val = (float)atoi(cmd + 2);
            if(val >= THRESHOLD_MIN && val <= THRESHOLD_MAX) {
                app->wifi_threshold = val;
                FURI_LOG_I(TAG, "BLE cmd: wifi thr=%d", (int)val);
            }
        }
        break;
    default:
        FURI_LOG_W(TAG, "BLE cmd: unknown '%c'", cmd[0]);
        break;
    }

    furi_mutex_release(app->mutex);
}

static uint16_t ble_serial_callback(SerialServiceEvent event, void* ctx) {
    App* app = ctx;

    if(event.event == SerialServiceEventTypeDataReceived) {
        // Copy incoming data to our buffer, process on newline
        for(uint16_t i = 0; i < event.data.size; i++) {
            uint8_t byte = event.data.buffer[i];
            if(byte == '\n' || byte == '\r') {
                if(app->ble_rx_len > 0) {
                    app->ble_rx_buf[app->ble_rx_len] = '\0';
                    ble_process_command(app, (const char*)app->ble_rx_buf, app->ble_rx_len);
                    app->ble_rx_len = 0;
                }
            } else if(app->ble_rx_len < BLE_RX_BUF_SIZE - 1) {
                app->ble_rx_buf[app->ble_rx_len++] = byte;
            }
        }
    }

    return 0;
}

// ── Scan Thread ────────────────────────────────────────────────

static int32_t scan_thread_worker(void* ctx) {
    App* app = ctx;
    uint32_t wifi_last_scan = 0;

    FURI_LOG_I(TAG, "Scan thread started");

    // Initialize sub-GHz radio (try external first, fall back to internal)
    subghz_devices_init();
    app->radio = subghz_devices_get_by_name(SUBGHZ_DEVICE_CC1101_EXT_NAME);
    if(app->radio) {
        if(!subghz_devices_begin(app->radio)) {
            FURI_LOG_W(TAG, "External CC1101 init failed, trying internal");
            app->radio = NULL;
        }
    }
    if(!app->radio) {
        app->radio = subghz_devices_get_by_name(SUBGHZ_DEVICE_CC1101_INT_NAME);
        if(app->radio) {
            if(!subghz_devices_begin(app->radio)) {
                FURI_LOG_E(TAG, "Internal CC1101 init also failed");
                app->radio = NULL;
            }
        }
    }
    if(app->radio) {
        subghz_devices_reset(app->radio);
        subghz_devices_idle(app->radio);
        subghz_devices_load_preset(app->radio, FuriHalSubGhzPresetOok650Async, NULL);
        FURI_LOG_I(TAG, "Radio initialized");
    } else {
        FURI_LOG_E(TAG, "No radio device available");
    }

    // Initialize WiFi UART
    app->expansion = furi_record_open(RECORD_EXPANSION);
    expansion_disable(app->expansion);

    app->serial = furi_hal_serial_control_acquire(FuriHalSerialIdUsart);
    if(app->serial) {
        furi_hal_serial_init(app->serial, WIFI_UART_BAUD);
        furi_hal_serial_async_rx_start(app->serial, wifi_rx_callback, app, false);
        FURI_LOG_I(TAG, "WiFi UART initialized");
    } else {
        FURI_LOG_W(TAG, "Could not acquire UART for WiFi board");
    }

    while(app->running) {
        if(!app->scanning) {
            furi_delay_ms(100);
            continue;
        }

        // Sub-GHz scan cycle
        subghz_scan_cycle(app);

        // WiFi scan (periodic)
        uint32_t now = furi_get_tick();
        if(app->serial && (now - wifi_last_scan > WIFI_SCAN_INTERVAL)) {
            // Parse any received data
            furi_mutex_acquire(app->mutex, FuriWaitForever);
            if(app->wifi_rx_len > 0) {
                wifi_parse_scan_results(app);
                app->wifi_rx_len = 0;
            }
            furi_mutex_release(app->mutex);

            // Send new scan command
            wifi_send_scan_command(app);
            wifi_last_scan = now;
        }

        furi_mutex_acquire(app->mutex, FuriWaitForever);
        app->scan_count++;
        furi_mutex_release(app->mutex);

        // BLE: send scan data at configured interval
        uint32_t ble_now = furi_get_tick();
        if(app->ble_connected &&
           (ble_now - app->ble_last_tx_tick >= BLE_SEND_INTERVAL_MS)) {
            ble_send_scan_data(app);
            app->ble_last_tx_tick = ble_now;
        }

        furi_delay_ms(SCAN_CYCLE_DELAY_MS);
    }

    // Cleanup sub-GHz
    if(app->radio) {
        subghz_devices_idle(app->radio);
        subghz_devices_sleep(app->radio);
        subghz_devices_end(app->radio);
    }
    subghz_devices_deinit();

    // Cleanup WiFi UART
    if(app->serial) {
        wifi_send_stop_command(app);
        furi_delay_ms(50);
        furi_hal_serial_async_rx_stop(app->serial);
        furi_hal_serial_deinit(app->serial);
        furi_hal_serial_control_release(app->serial);
        app->serial = NULL;
    }

    expansion_enable(app->expansion);
    furi_record_close(RECORD_EXPANSION);

    FURI_LOG_I(TAG, "Scan thread stopped");
    return 0;
}

// ── UI Rendering ───────────────────────────────────────────────

static float rssi_normalize(float rssi) {
    float n = (rssi - RSSI_FLOOR) / (RSSI_CEIL - RSSI_FLOOR);
    if(n < 0.0f) n = 0.0f;
    if(n > 1.0f) n = 1.0f;
    return n;
}

static void render_subghz_tab(Canvas* canvas, App* app) {
    canvas_set_font(canvas, FontSecondary);

    for(uint8_t i = 0; i < SUBGHZ_NUM_BANDS; i++) {
        SubGhzBand* band = &app->bands[i];
        uint8_t y = HEADER_H + 2 + (i * BAND_H);

        // Frequency label
        canvas_draw_str(canvas, 1, y + 7, band->label);

        // RSSI bar background
        canvas_draw_frame(canvas, BAR_X, y + 1, BAR_W, BAR_H);

        // RSSI bar fill
        float fill = rssi_normalize(band->rssi_avg);
        uint8_t fill_w = (uint8_t)(fill * (float)(BAR_W - 2));
        if(fill_w > 0) {
            canvas_draw_box(canvas, BAR_X + 1, y + 2, fill_w, BAR_H - 2);
        }

        // Threshold marker on bar
        float thr_pos = rssi_normalize(app->subghz_threshold);
        uint8_t thr_x = BAR_X + 1 + (uint8_t)(thr_pos * (float)(BAR_W - 2));
        canvas_draw_line(canvas, thr_x, y, thr_x, y + BAR_H + 1);

        // RSSI value
        char val[8];
        snprintf(val, sizeof(val), "%d", (int)band->rssi_avg);
        canvas_draw_str(canvas, RSSI_VAL_X, y + 7, val);

        // Jam indicator
        if(band->jammed) {
            canvas_set_font(canvas, FontPrimary);
            canvas_draw_str(canvas, JAM_X, y + 8, "!");
            canvas_set_font(canvas, FontSecondary);
        }
    }

    // Footer
    uint8_t fy = SCREEN_H - 1;
    canvas_draw_line(canvas, 0, fy - 9, SCREEN_W, fy - 9);

    if(app->subghz_jammed_count > 0) {
        canvas_set_font(canvas, FontPrimary);
        char st[24];
        snprintf(st, sizeof(st), "! JAM x%d", app->subghz_jammed_count);
        canvas_draw_str(canvas, 2, fy, st);
    } else if(app->scanning) {
        canvas_draw_str(canvas, 2, fy, "Clear");
    } else {
        canvas_set_font(canvas, FontSecondary);
        canvas_draw_str(canvas, 2, fy, "OK: Start");
    }

    canvas_set_font(canvas, FontSecondary);
    char thr[12];
    snprintf(thr, sizeof(thr), "T:%ddB", (int)app->subghz_threshold);
    canvas_draw_str_aligned(canvas, SCREEN_W - 2, fy, AlignRight, AlignBottom, thr);
}

static void render_wifi_tab(Canvas* canvas, App* app) {
    canvas_set_font(canvas, FontSecondary);

    if(!app->wifi_board_connected && !app->serial) {
        canvas_draw_str_aligned(
            canvas, SCREEN_W / 2, 28, AlignCenter, AlignCenter, "WiFi board not detected");
        canvas_draw_str_aligned(
            canvas, SCREEN_W / 2, 40, AlignCenter, AlignCenter, "Check UART connection");
        return;
    }

    // WiFi channels
    for(uint8_t i = 0; i < WIFI_NUM_CHANNELS; i++) {
        WifiChannel* ch = &app->wifi_channels[i];
        uint8_t y = HEADER_H + 2 + (i * 12);

        // Channel label
        char lbl[8];
        snprintf(lbl, sizeof(lbl), "Ch%d", ch->channel);
        canvas_draw_str(canvas, 1, y + 8, lbl);

        // Noise bar
        canvas_draw_frame(canvas, BAR_X, y + 2, BAR_W, BAR_H);
        float fill = rssi_normalize((float)ch->noise_floor);
        uint8_t fill_w = (uint8_t)(fill * (float)(BAR_W - 2));
        if(fill_w > 0) {
            canvas_draw_box(canvas, BAR_X + 1, y + 3, fill_w, BAR_H - 2);
        }

        // AP count and noise
        char info[16];
        snprintf(info, sizeof(info), "%ddB %dAP", ch->noise_floor, ch->ap_count);
        canvas_draw_str(canvas, RSSI_VAL_X - 4, y + 8, info);

        if(ch->jammed) {
            canvas_set_font(canvas, FontPrimary);
            canvas_draw_str(canvas, JAM_X, y + 8, "!");
            canvas_set_font(canvas, FontSecondary);
        }
    }

    // Deauth counter
    uint8_t info_y = HEADER_H + 2 + (WIFI_NUM_CHANNELS * 12) + 2;
    char deauth_str[24];
    snprintf(deauth_str, sizeof(deauth_str), "Deauth: %lu", (unsigned long)app->wifi_deauth_count);
    canvas_draw_str(canvas, 1, info_y + 7, deauth_str);

    char aps_str[16];
    snprintf(aps_str, sizeof(aps_str), "APs: %d", app->wifi_total_aps);
    canvas_draw_str(canvas, 80, info_y + 7, aps_str);

    // Footer
    uint8_t fy = SCREEN_H - 1;
    canvas_draw_line(canvas, 0, fy - 9, SCREEN_W, fy - 9);

    if(app->wifi_jammed_count > 0) {
        canvas_set_font(canvas, FontPrimary);
        char st[24];
        snprintf(st, sizeof(st), "! JAM x%d", app->wifi_jammed_count);
        canvas_draw_str(canvas, 2, fy, st);
    } else if(app->wifi_board_connected) {
        canvas_draw_str(canvas, 2, fy, app->scanning ? "Clear" : "OK: Start");
    } else {
        canvas_draw_str(canvas, 2, fy, "Waiting...");
    }

    canvas_set_font(canvas, FontSecondary);
    char thr[12];
    snprintf(thr, sizeof(thr), "T:%ddB", (int)app->wifi_threshold);
    canvas_draw_str_aligned(canvas, SCREEN_W - 2, fy, AlignRight, AlignBottom, thr);
}

static void render_callback(Canvas* canvas, void* ctx) {
    App* app = ctx;
    furi_mutex_acquire(app->mutex, FuriWaitForever);

    canvas_clear(canvas);

    // Header with tab selector
    canvas_set_font(canvas, FontPrimary);
    if(app->active_tab == TabSubGhz) {
        canvas_draw_str(canvas, 2, 10, "[Sub-GHz]");
        canvas_set_font(canvas, FontSecondary);
        canvas_draw_str(canvas, 70, 9, "WiFi >");
    } else {
        canvas_set_font(canvas, FontSecondary);
        canvas_draw_str(canvas, 2, 9, "< Sub-GHz");
        canvas_set_font(canvas, FontPrimary);
        canvas_draw_str(canvas, 84, 10, "[WiFi]");
    }

    // Scanning indicator
    if(app->scanning) {
        const char* dots[] = {".", "..", "..."};
        canvas_set_font(canvas, FontSecondary);
        canvas_draw_str(canvas, 116, 9, dots[app->scan_count % 3]);
    }

    canvas_draw_line(canvas, 0, HEADER_H, SCREEN_W, HEADER_H);

    // Tab content
    if(app->active_tab == TabSubGhz) {
        render_subghz_tab(canvas, app);
    } else {
        render_wifi_tab(canvas, app);
    }

    furi_mutex_release(app->mutex);
}

// ── Input Handling ─────────────────────────────────────────────

static void input_callback(InputEvent* event, void* ctx) {
    App* app = ctx;
    furi_message_queue_put(app->queue, event, FuriWaitForever);
}

// ── App Lifecycle ──────────────────────────────────────────────

static App* app_alloc(void) {
    App* app = malloc(sizeof(App));
    memset(app, 0, sizeof(App));

    // Initialize sub-GHz bands
    for(uint8_t i = 0; i < SUBGHZ_NUM_BANDS; i++) {
        app->bands[i].frequency = FREQ_TABLE[i].freq;
        app->bands[i].label = FREQ_TABLE[i].label;
        app->bands[i].rssi = RSSI_FLOOR;
        app->bands[i].rssi_avg = RSSI_FLOOR;
        app->bands[i].peak_rssi = RSSI_FLOOR;
    }

    // Initialize WiFi channels
    for(uint8_t i = 0; i < WIFI_NUM_CHANNELS; i++) {
        app->wifi_channels[i].channel = WIFI_CH_LIST[i];
        app->wifi_channels[i].noise_floor = -90;
    }

    app->subghz_threshold = SUBGHZ_DEFAULT_THR;
    app->wifi_threshold = WIFI_DEFAULT_THR;
    app->active_tab = TabSubGhz;
    app->running = true;
    app->scanning = true;

    // Mutex
    app->mutex = furi_mutex_alloc(FuriMutexTypeNormal);

    // Event queue
    app->queue = furi_message_queue_alloc(8, sizeof(InputEvent));

    // GUI
    app->view_port = view_port_alloc();
    view_port_draw_callback_set(app->view_port, render_callback, app);
    view_port_input_callback_set(app->view_port, input_callback, app);

    app->gui = furi_record_open(RECORD_GUI);
    gui_add_view_port(app->gui, app->view_port, GuiLayerFullscreen);

    // Notifications
    app->notif = furi_record_open(RECORD_NOTIFICATION);

    // BLE serial profile
    app->bt = furi_record_open(RECORD_BT);
    app->ble_profile = bt_profile_start(app->bt, ble_profile_serial, NULL);
    if(app->ble_profile) {
        ble_profile_serial_set_event_callback(
            app->ble_profile, BLE_RX_BUF_SIZE, ble_serial_callback, app);
        bt_set_status_changed_callback(app->bt, ble_status_callback, app);
        FURI_LOG_I(TAG, "BLE serial profile started");
    } else {
        FURI_LOG_E(TAG, "Failed to start BLE serial profile");
    }

    // Scan thread
    app->scan_thread = furi_thread_alloc_ex("JamScan", 4096, scan_thread_worker, app);
    furi_thread_start(app->scan_thread);

    return app;
}

static void app_free(App* app) {
    // Stop scan thread
    app->running = false;
    if(app->scan_thread) {
        furi_thread_join(app->scan_thread);
        furi_thread_free(app->scan_thread);
    }

    // GUI cleanup
    view_port_enabled_set(app->view_port, false);
    gui_remove_view_port(app->gui, app->view_port);
    view_port_free(app->view_port);
    furi_record_close(RECORD_GUI);

    furi_record_close(RECORD_NOTIFICATION);

    // BLE cleanup
    if(app->bt) {
        bt_set_status_changed_callback(app->bt, NULL, NULL);
        bt_profile_restore_default(app->bt);
        furi_record_close(RECORD_BT);
    }

    furi_message_queue_free(app->queue);
    furi_mutex_free(app->mutex);
    free(app);
}

// ── Entry Point ────────────────────────────────────────────────

int32_t jammer_detector_app(void* p) {
    UNUSED(p);

    App* app = app_alloc();
    FURI_LOG_I(TAG, "Jammer Detector started");

    InputEvent event;
    bool running = true;

    while(running) {
        FuriStatus status = furi_message_queue_get(app->queue, &event, 100);

        if(status == FuriStatusOk) {
            if(event.type == InputTypePress || event.type == InputTypeRepeat) {
                furi_mutex_acquire(app->mutex, FuriWaitForever);

                switch(event.key) {
                case InputKeyBack:
                    running = false;
                    break;

                case InputKeyOk:
                    app->scanning = !app->scanning;
                    if(!app->scanning && app->serial) {
                        wifi_send_stop_command(app);
                    }
                    break;

                case InputKeyUp: {
                    // Raise threshold (less sensitive)
                    float* thr = (app->active_tab == TabSubGhz) ? &app->subghz_threshold :
                                                                   &app->wifi_threshold;
                    *thr += THRESHOLD_STEP;
                    if(*thr > THRESHOLD_MAX) *thr = THRESHOLD_MAX;
                    break;
                }

                case InputKeyDown: {
                    // Lower threshold (more sensitive)
                    float* thr = (app->active_tab == TabSubGhz) ? &app->subghz_threshold :
                                                                   &app->wifi_threshold;
                    *thr -= THRESHOLD_STEP;
                    if(*thr < THRESHOLD_MIN) *thr = THRESHOLD_MIN;
                    break;
                }

                case InputKeyLeft:
                    if(app->active_tab > 0)
                        app->active_tab--;
                    else
                        app->active_tab = TabCount - 1;
                    break;

                case InputKeyRight:
                    app->active_tab = (app->active_tab + 1) % TabCount;
                    break;

                default:
                    break;
                }

                furi_mutex_release(app->mutex);
            }
        }

        view_port_update(app->view_port);
    }

    app_free(app);
    FURI_LOG_I(TAG, "Jammer Detector stopped");
    return 0;
}
