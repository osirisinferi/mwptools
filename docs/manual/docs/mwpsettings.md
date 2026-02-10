### List of mwp settings

| Name | Summary | Description | Default |
| ---- | ------- | ----------- | ------ |
| <a name="option-adjust-tz">adjust-tz</a> | Adjust FC's TZ (and DST) | Option for whether mwp should adjust FC's TZ (and DST) based on the local clock | true |
| <a name="option-alt-prefer-agl">alt-prefer-agl</a> | Altitude / AGL Display | If true, where valid DEM is available for home and vehicle locations, AGL (Above Ground Level) will be shown in place of home relative altitude. | false |
| <a name="option-armed-msp-placebo">armed-msp-placebo</a> | Antidote to armed menus placebo | Whether to suppress desensitising of MSP action items when armed. | false |
| <a name="option-arming-speak">arming-speak</a> | Speak arming states | Whether to reporting arming state by audio | false |
| <a name="option-atexit">atexit</a> | Something that is executed at exit | e.g. <tt>gsettings set org.gnome.settings-daemon.plugins.power idle-dim true</tt>. See also <tt>manage-power</tt> (and consider setting <tt>manage-power</tt> to <tt>true</tt> instead). | "" |
| <a name="option-atstart">atstart</a> | Something that is executed at startup | e.g. <tt>gsettings set org.gnome.settings-daemon.plugins.power idle-dim false</tt>. See also <tt>manage-power</tt> (and consider setting to true). | "" |
| <a name="option-audio-on-arm">audio-on-arm</a> | Start audio on arm | Option to start audio on arm (and stop on disarm) | true |
| <a name="option-auto-follow">auto-follow</a> | Set auto-follow | Option to set auto-follow on start (track vehicle) | true |
| <a name="option-auto-restore-mission">auto-restore-mission</a> | Whether to automatically import a mission in FC memory to MWP | If the FC holds a valid mission in memory, and there is no mission loaded into MWP, this setting controls whether MWP automatically downloads the mission. | false |
| <a name="option-autoload-geozones">autoload-geozones</a> | Autoload geozones from FC | Autoload geozones from FC on FC connect, remove from display on FC disconnect | false |
| <a name="option-autoload-safehomes">autoload-safehomes</a> | Load safehomes on connect | If true, then safehomes will be loaded from the FC on connection. | false |
| <a name="option-baudrate">baudrate</a> | Baud rate | Serial baud rate | 115200 |
| <a name="option-beep">beep</a> | Beep for alerts | Option to emit an alert sound for alerts. | true |
| <a name="option-blackbox-decode">blackbox-decode</a> | Name of the blackbox_decode application | Name of the blackbox_decode application (in case there are separate for iNav and betaflight) | "blackbox_decode" |
| <a name="option-bluez-disco">bluez-disco</a> | Use Bluetooth discovery | (Linux only) Only discovered Bluetooth serial devices with non-zero RSSI will be offered | true |
| <a name="option-default-altitude">default-altitude</a> | Default altitude | Default Altitude for mission (m) | 20 |
| <a name="option-default-latitude">default-latitude</a> | Default Latitude | Default Latitude when no GPS | 50.909528 |
| <a name="option-default-loiter">default-loiter</a> | Default Loiter time | Default Loiter time | 30 |
| <a name="option-default-longitude">default-longitude</a> | Default Longitude | Default Longitude when no GPS | -1.532936 |
| <a name="option-default-map">default-map</a> | Default Map | Default map *key* | "" |
| <a name="option-default-nav-speed">default-nav-speed</a> | Default Nav speed | Default Nav speed (m/s). For calculating durations only. | 7.0 |
| <a name="option-default-video-uri">default-video-uri</a> | Default video URI | Default entry in the video player URI chooser | "" |
| <a name="option-default-zoom">default-zoom</a> | Default Map zoom | Default map zoom | 15 |
| <a name="option-delta-minspeed">delta-minspeed</a> | Minimum speed for elapsed distance updates | Minimum speed for elapsed distance updates (m/s). Default is zero, which means the elapsed distance is always updated; larger values will take out hover / jitter movements. | 0.0 |
| <a name="option-device-names">device-names</a> | Device names | A list of device names to be added to those that can be auto-discovered | [] |
| <a name="option-display-distance">display-distance</a> | Distance units | 0=metres, 1=feet, 2=yards | 0 |
| <a name="option-display-dms">display-dms</a> | Position display | Show positions as dd:mm:ss rather than decimal degrees | false |
| <a name="option-display-speed">display-speed</a> | Speed units | 0=metres/sec, 1=kilometres/hour, 2=miles/hour, 3=knots | 0 |
| <a name="option-dump-unknown">dump-unknown</a> | dump unknown | dump unknown message payload (debug aid) | false |
| <a name="option-espeak-voice">espeak-voice</a> | Default espeak voice | Default espeak voice (see espeak documentation) | "en" |
| <a name="option-flash-warn">flash-warn</a> | Flash storage warning | If a dataflash is configured for black box, and this key is non-zero, a warning is generated if the data flash is greater than "flash-warn" percent full. | 0 |
| <a name="option-flite-voice-file">flite-voice-file</a> | Default flite voice file | Default flite voice file (full path, *.flitevox), see flite documentation) | "" |
| <a name="option-forward">forward</a> | Types of message to forward | Types of message to forward (none, LTM, minLTM, minMAV, all, MSP1, MSP2, MAV1, MAV2) | "minLTM" |
| <a name="option-ga-alt">ga-alt</a> | Units for GA (ADSB) Altiude | 0=m, 1=ft, 2=FL | 0 |
| <a name="option-ga-range">ga-range</a> | Units for GA (ADSB) Range | 0=m, 1=km, 2=miles, 3=nautical miles | 0 |
| <a name="option-ga-speed">ga-speed</a> | Units for GA (ADSB) Speed | 0=m/s, 1=kph, 2=mph, 3=knots | 0 |
| <a name="option-geouser">geouser</a> | User account on geonames.org | A user account to query geonames.org for blackbox log timezone info. A default account of 'mwptools' is provided; however users are requested to create their own account. | "mwptools" |
| <a name="option-gpsd-host">gpsd-host</a> | Gpsd provider | Provider for GCS icon location via gpsd. Default is "localhost", can be set to other host name or IP address. Setting blank ('') disables. | "localhost" |
| <a name="option-gpsintvl">gpsintvl</a> | Gps sanity time (m/s) | Gps sanity time (m/s), check for current fix | 2000 |
| <a name="option-ident-limit">ident-limit</a> | MSP_IDENT limit for MSP recognition | Timeout value in seconds for a MSP FC to reply to a MSP_INDENT probe. Effectively a timeout counter in seconds. Set to a negative value to disable. | 60 |
| <a name="option-ignore-nm">ignore-nm</a> | Ignore Network Manager | Linux / FreeBSD : Set to true to always ignore NM status (may slow down startup) | false |
| <a name="option-kml-path">kml-path</a> | Directory for KML overlays | Directory for KML overlays, default / not set = current directory | "" |
| <a name="option-log-on-arm">log-on-arm</a> | Start logging on arm | Option to start logging on arm (and stop on disarm) | false |
| <a name="option-log-path">log-path</a> | Directory for replay log files | Directory for log files (for replay), default = current directory | "" |
| <a name="option-log-save-path">log-save-path</a> | Directory for storing log files | Directory for log files (for save), default / not set = current directory | "" |
| <a name="option-los-margin">los-margin</a> | Margin(m) for LOS Analysis | Margin(m) for LOS Analysis | 0 |
| <a name="option-mag-sanity">mag-sanity</a> | Enable mag sanity checking | Mwp offers a primitive mag sanity checker that compares compass heading with GPS course over the ground using LTM (only). There are various hard-coded constraints (speed > 3m/s, certain flight modes) and two configurable parameters that should be set here in order to enable this check. The parameters are angular difference (⁰) and duration (s). The author finds a settings of 45,3 (i.e. 45⁰ over 3 seconds) works OK, detecting real instances (a momentarily breaking cable) and not reporting false positives. | "" |
| <a name="option-manage-power">manage-power</a> | Manage power and screen | Whether to manage idle and screen saver | false |
| <a name="option-map-sources">map-sources</a> | Additional Map sources | JSON file defining additional map sources | "" |
| <a name="option-mapbox-apikey">mapbox-apikey</a> | Mapbox API Key | Mapbox API key, enables Mapbox as a map Provider. Setting blank ('') disables, unless the API key is in the <tt>libsecret</tt> credential store. | "" |
| <a name="option-mavlink-sysid">mavlink-sysid</a> | Sysid for synthesised MAVLink |  | 106 |
| <a name="option-max-climb-angle">max-climb-angle</a> | Maximum climb angle highlight for terrain analysis | If non-zero, any climb angles exceeding the specified value will be highlighted in Terrain Analysis - Climb / Dive report. Note that the absolute value is taken as a positive (climb) angle | 0.0 |
| <a name="option-max-dive-angle">max-dive-angle</a> | Maximum dive angle highlight for terrain analysis | If non-zero, any dive angles exceeding the specified value will be highlighted in Terrain Analysis Climb / Dive report. Note that the absolute value is taken as a negative (dive) angle | 0.0 |
| <a name="option-max-home-delta">max-home-delta</a> | Home position delta (m) | Maximum variation of home position without verbal alert | 2.5 |
| <a name="option-max-radar-slots">max-radar-slots</a> | Maximum number of INAV Radar vehicles | Maximum number of vehicles reported by INAV Radar | 4 |
| <a name="option-max-wps">max-wps</a> | Maximum number of WP supported | Maximum number of WP supported (should match most capable FC firmware) | 120 |
| <a name="option-min-dem-zoom">min-dem-zoom</a> | Minimum zoom for DEM loading | DEMs will not be fetched if zoom is below this value | 9 |
| <a name="option-mission-icon-alpha">mission-icon-alpha</a> | Alpha for mission icons | Alpha (opacity) for mission icons in the range 0 - 255. | 160 |
| <a name="option-mission-meta-tag">mission-meta-tag</a> | Use meta vice mwp in mission file | If true, the legacy 'mwp' tag for optional data in mission files is named 'meta' | false |
| <a name="option-mission-path">mission-path</a> | Directory for mission files | Directory for mission files, default / not set = current directory | "" |
| <a name="option-msp2-adsb">msp2-adsb</a> | MSP2_ADSB_VEHICLE_LIST usage | Options for requesting MSP2_ADSB_VEHICLE_LIST. "off": never request, "on:" always request, "auto:" heuristic based on serial settings / bandwidth | "off" |
| <a name="option-msprc-cycletime">msprc-cycletime</a> | MSP_SET_RAW_RC cycle time (microseconds) | Cycle time (ms) for MSP_SET_RAW_RC messages (if enabled). INAV requires a minimum of 5Hz refresh (200ms). A lower cycle time will improve RC response but reduce the MSP telemetry refresh rate | 150 |
| <a name="option-msprc-enabled">msprc-enabled</a> | MSP_SET_RAW_RC enablement | Whether MSP_SET_RAW_RC message transmission is enabled. Requires a mapping file | false |
| <a name="option-msprc-full-duplex">msprc-full-duplex</a> | MSP_SET_RAW_RC full duplex transmission | Use full duplex transmission for MSP_SET_RAW_RC messages. This will better ensure that the cycle-time requirement is met. <b>If the device does not support full duplex, enabling this will result in major telemetry failure</b>. | false |
| <a name="option-msprc-settings">msprc-settings</a> | Handset Mapping file | Mapping file defining the mapping between handset input devices to RC channels for MSP_SET_RAW_RC messages | "" |
| <a name="option-mwxml-version">mwxml-version</a> | MultiWii Mission XML version | Version value in MW XML mission files. Legacy MW requires <tt>2.3 pre8</tt>. Note that INAV mission files may not be NOT compatible with legacy MW (and vice versa). If not set, the mwp version number is used. | "" |
| <a name="option-no-poller-pause">no-poller-pause</a> | Don't pause the MSP poller for bulk transfers | Traditionally, mwp pauses the MSP poller for bulk transfers (WP, Geozone, Safehome). This option allows polling to continue, interleaved with the bulk transfer. | false |
| <a name="option-osd-mode">osd-mode</a> | Data items overlaid on the map OSD | 0 = none, 1 = current WP/Max WP, 2 = next WP distance and course. This is a mask, so 3 means both OSD items. | 3 |
| <a name="option-p-height">p-height</a> | Internal setting [p] |  | 720 |
| <a name="option-p-is-fullscreen">p-is-fullscreen</a> | Internal setting [p] |  | false |
| <a name="option-p-is-maximised">p-is-maximised</a> | Internal setting [p] |  | true |
| <a name="option-p-pane-vertical">p-pane-vertical</a> | Internal setting [p] | Please do not change this unless you appreciate the consequences | true |
| <a name="option-p-pane-width">p-pane-width</a> | Internal setting [p] | Please do not change this unless you appreciate the consequences | 0 |
| <a name="option-p-width">p-width</a> | Internal setting [p] |  | 1280 |
| <a name="option-poll-timeout">poll-timeout</a> | Poll messages timeout (ms) | Timeout in milliseconds for telemetry poll messages. Note that timer loop has a resolution of 10ms. | 900 |
| <a name="option-pos-is-centre">pos-is-centre</a> | Determines position label content | Whether the position label is the map centre or the pointer location | false |
| <a name="option-radar-alert-altitude">radar-alert-altitude</a> | Altitude below which ADS-B alerts may be generated | Target altitude (metres) below which ADS-B proximity alerts may be generated. Requires that 'radar-alert-range' is also set (non-zero). Setting to 0 disables. Note that ADS-B altitudes are AMSL (or geoid). | 0 |
| <a name="option-radar-alert-audio">radar-alert-audio</a> | Audible radar alert type | Type of audible alert for "radar" proximity (none, chime, speak, both). | "chime" |
| <a name="option-radar-alert-min-speed">radar-alert-min-speed</a> | Speed above which ADS-B alerts may be generated | Target speed (metres/sec) above which ADS-B proximity alerts may be generated. Requires that 'radar-alert-altitude' and "radar-alert-range" are also set. | 10 |
| <a name="option-radar-alert-range">radar-alert-range</a> | Range below which ADS-B alerts may be generated | Target range (metres) below which ADS-B proximity alerts may be generated. Requires that 'radar-alert-altitude' is also set (non-zero). Setting to 0 disables. | 0 |
| <a name="option-radar-list-max-altitude">radar-list-max-altitude</a> | Maximum altitude for targets to show in the radar list view | Maximum altitude (metres) to include targets in the radar list view. Targets higher than this value will show only in the map view. This is mainly for ADS-B receivers where there is no need for high altitude targets to be shown. Setting to 0 disables. Note that ADS-B altitudes are AMSL (or geoid). | 0 |
| <a name="option-radar-range-colour">radar-range-colour</a> | Radar alert range rings colour [c] | Radar alert range ring colour as well know string or CC hex (#rrggbbaa). Requires radar alert range and altitude is set | "" |
| <a name="option-rings-colour">rings-colour</a> | Range rings colour [c] | Range rings colour as well know string or CSS hex (#rrggbbaa) | "#ffffff20" |
| <a name="option-rth-autoland">rth-autoland</a> | Set land on RTH waypoints | Automatically assert land on RTH waypoints | false |
| <a name="option-say-bearing">say-bearing</a> | Whether audio report includes bearing | Whether audio report includes bearing | true |
| <a name="option-show-sticks">show-sticks</a> | Whether to show stick poisitons in log replay | If "yes", stick position is shown bottom right during log replay, if "no" , never shown. If "icon", then it shown iconified (bottom right) | "icon" |
| <a name="option-sidebar-type">sidebar-type</a> | Internal setting [p] | Options for the sidebar type. Unless you know better, leave at auto | "auto" |
| <a name="option-smartport-fuel-unit">smartport-fuel-unit</a> | User selected fuel type | Units label for telemetry "fuel" (none, %, mAh, mWh). Used by S.Port, MSP2_ANALOG and Blackbox replay. | "none" |
| <a name="option-speak-amps">speak-amps</a> | When to speak amps/hr used | Enumeration of none, live-n, all-n n=1,2,4 : n = how often spoken (modulus basically) | "none" |
| <a name="option-speak-interval">speak-interval</a> | Interval between voice prompts | Interval between voice prompts, 0 disables | 15 |
| <a name="option-speech-api">speech-api</a> | API for speech synthesis | On of espeak, speechd, flite. Only change this if you know you have the required development files at build time | "espeak" |
| <a name="option-speechd-voice">speechd-voice</a> | Default speechd voice | Default speechd voice (see speechd documentation) | "male1" |
| <a name="option-sqlite-log-path">sqlite-log-path</a> | Directory to save SQLite log files | Directory to save SQLite log files, if not set, SQLite log files ("Interactive FlightLog replay" are not persisted. | "" |
| <a name="option-stats-timeout">stats-timeout</a> | Timeout for flight statistics display (s) | Timeout before the flight statistics popup automatically closes. A value of 0 means no timeout. | 30 |
| <a name="option-symbol-scale">symbol-scale</a> | Symbol scale | Symbol scale factor, scales map symbols as multiplier (see also <tt>touch-scale</tt>), | 1.0 |
| <a name="option-touch-drag-disconnected">touch-drag-disconnected</a> | Touch drag behaviour | If true, dragging a mission point on a touch screen will disconnect the marker from the path, and reconnect it when the drag is completed. This may improve touch drag behaviour. | true |
| <a name="option-touch-scale">touch-scale</a> | Touch symbol scale | Symbol scale factor, scales map symbols as multiplier (for touch screens); (see also <tt>symbol-scale</tt>), | 1.0 |
| <a name="option-uc-mission-tags">uc-mission-tags</a> | Upper case mission XML tags | If true, MISSION, VERSION and MISSIONITEM tags are upper case (for interoperability with legacy Android applications) | false |
| <a name="option-uilang">uilang</a> | Language Handling | "en" do everything as English (UI numeric decimal points, voice), "ev" do voice as English (so say 'point' for decimals even when shown as 'comma') | "" |
| <a name="option-use-fallback-video">use-fallback-video</a> | Use fallback video player | If true, mwp will use a fallback video player, which will (a) work on Ubuntu 24.04 and derivatives and (b) work on Windows machines that crash with the default player. The downsides of the fallback player include (i) Higher latency for RTSP (c.2000ms) and (ii) no USB Video on Windows. | false |
| <a name="option-vario-deadband">vario-deadband</a> | Vario Deadband | Deadband in which flight is considered level. The default of 1.0m/s means that vario between -0.5m/s and 0.5m/s will be considered 0. | 1.0 |
| <a name="option-vario-prefer-calc">vario-prefer-calc</a> | Vario source | For altitude sources that provide vario from the FC, setting this key to true means mwp will ignore the FC provided vario and instead calculate vario from changes in altitude. | false |
| <a name="option-view-mode">view-mode</a> | UAV view mode | Options for model view map display | "inview" |
| <a name="option-vlevels">vlevels</a> | Voltage levels | Semi-colon(;) separated list of *cell* voltages values for transition between voltage label colours | "" |
| <a name="option-wp-dist-size">wp-dist-size</a> | Font size (points) for OSD WP distance display | Font size (points) for OSD WP distance display | 56.0 |
| <a name="option-wp-spotlight">wp-spotlight</a> | Style colour for the 'next waypoint' highlight [c] | Defines CSS hex (RGBA) colour for 'next way point' highlight | "#ffffff60" |
| <a name="option-wp-text-style">wp-text-style</a> | Style of text used for next WP display [f][c] | Defines the way the WP numbers are displayed. Font, size and CSS hex (RGBA) description (or well known name, with alpha) | "Sans 72/#ff000060" |
| <a name="option-zone-detect">zone-detect</a> | Application to return timezone from location | If supplied, the application will be used to return the timezone (in preference to geonames.org). The application should take latitude and longitude as parameters. See samples/tzget.sh | "" |
