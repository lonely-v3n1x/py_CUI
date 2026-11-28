# _cui.pxd - Cython declarations for CUI 1.3.1 (https://github.com/yappologistic/CUI)
# Declares the subset of the C API used by _cui.pyx.
#
# CUI_IMPLEMENTATION is defined by setup.py (define_macros), so the
# amalgamated header emits its implementation into the generated C file.

from libc.stdint cimport uint32_t, uintptr_t
from libc.stddef cimport size_t
from libc.stdbool cimport bool

ctypedef uint32_t cui_id
ctypedef uintptr_t cui_texture
ctypedef int cui_font

cdef extern from "cui_single.h":

    # ---- opaque handles -------------------------------------------------
    cdef struct cui_app:
        pass

    cdef struct cui_ctx:
        pass

    # ---- enums -----------------------------------------------------------
    enum cui_theme_mode:
        CUI_THEME_LIGHT
        CUI_THEME_DARK

    enum cui_accent:
        CUI_ACCENT_NEUTRAL
        CUI_ACCENT_VIOLET
        CUI_ACCENT_BLUE
        CUI_ACCENT_GREEN
        CUI_ACCENT_AMBER
        CUI_ACCENT_ORANGE
        CUI_ACCENT_CORAL
        CUI_ACCENT_ROSE
        CUI_ACCENT_COUNT

    enum cui_renderer_kind:
        CUI_RENDERER_AUTO
        CUI_RENDERER_OPENGL
        CUI_RENDERER_SOFTWARE

    enum cui_file_dialog_kind:
        CUI_FILE_OPEN
        CUI_FILE_SAVE
        CUI_FILE_FOLDER

    enum cui_button_variant:
        CUI_BUTTON_DEFAULT
        CUI_BUTTON_SECONDARY
        CUI_BUTTON_PRIMARY
        CUI_BUTTON_OUTLINE
        CUI_BUTTON_GHOST
        CUI_BUTTON_DANGER
        CUI_BUTTON_LINK

    enum cui_control_size:
        CUI_SIZE_MD
        CUI_SIZE_SM
        CUI_SIZE_LG

    enum cui_size_kind:
        CUI_SIZE_FIT
        CUI_SIZE_GROW
        CUI_SIZE_FIXED
        CUI_SIZE_PERCENT

    enum cui_dir:
        CUI_COLUMN
        CUI_ROW
        CUI_STACK
        CUI_GRID

    enum cui_align:
        CUI_ALIGN_DEFAULT
        CUI_ALIGN_START
        CUI_ALIGN_CENTER
        CUI_ALIGN_END
        CUI_ALIGN_STRETCH

    enum cui_justify:
        CUI_JUSTIFY_START
        CUI_JUSTIFY_CENTER
        CUI_JUSTIFY_END
        CUI_JUSTIFY_BETWEEN
        CUI_JUSTIFY_AROUND

    enum cui_elevation:
        CUI_ELEVATION_NONE
        CUI_ELEVATION_RESTING
        CUI_ELEVATION_RAISED
        CUI_ELEVATION_FLOATING

    enum cui_text_align:
        CUI_TEXT_START
        CUI_TEXT_CENTER
        CUI_TEXT_RIGHT
        CUI_TEXT_LEFT
        CUI_TEXT_END

    enum cui_tabs_variant:
        CUI_TABS_UNDERLINE
        CUI_TABS_PILL

    enum cui_placement:
        CUI_PLACE_BOTTOM_START
        CUI_PLACE_BOTTOM
        CUI_PLACE_BOTTOM_END
        CUI_PLACE_TOP_START
        CUI_PLACE_TOP
        CUI_PLACE_TOP_END
        CUI_PLACE_RIGHT_START
        CUI_PLACE_LEFT_START
        CUI_PLACE_RIGHT
        CUI_PLACE_LEFT

    enum cui_tone:
        CUI_TONE_NEUTRAL
        CUI_TONE_INFO
        CUI_TONE_SUCCESS
        CUI_TONE_WARNING
        CUI_TONE_DANGER
        CUI_TONE_VIOLET
        CUI_TONE_TEAL
        CUI_TONE_ROSE
        CUI_TONE_ACCENT

    enum cui_direction:
        CUI_DIRECTION_INHERIT
        CUI_DIRECTION_LTR
        CUI_DIRECTION_RTL
        CUI_DIRECTION_AUTO

    # ---- basic structs ----------------------------------------------------
    struct cui_vec2:
        float x
        float y

    struct cui_rect:
        float x
        float y
        float w
        float h

    struct cui_color:
        unsigned char r
        unsigned char g
        unsigned char b
        unsigned char a

    struct cui_size:
        cui_size_kind kind
        float value

    # ---- app --------------------------------------------------------------
    struct cui_app_desc:
        const char *title
        int width
        int height
        int min_width
        int min_height
        bool fixed_size
        bool continuous
        bool no_vsync
        bool hidden
        cui_renderer_kind renderer
        cui_theme_mode theme
        cui_accent accent
        bool follow_system_theme

    struct cui_file_dialog_opts:
        cui_file_dialog_kind kind
        const char *title
        const char *filter_name
        const char *filter
        const char *default_name

    cui_app *cui_app_create(const cui_app_desc *desc)
    void cui_app_destroy(cui_app *app)
    bool cui_app_frame(cui_app *app) noexcept nogil
    cui_ctx *cui_app_ui(cui_app *app)
    void cui_app_quit(cui_app *app)
    void cui_app_set_title(cui_app *app, const char *title)
    void cui_app_set_size(cui_app *app, int width, int height)
    cui_vec2 cui_app_size(cui_app *app)
    bool cui_app_is_software(cui_app *app)
    void *cui_app_native_window(cui_app *app)
    const char *cui_app_backend(cui_app *app)
    bool cui_app_open_url(const char *url)
    bool cui_app_file_dialog(cui_app *app, const cui_file_dialog_opts *opts,
                             char *out, size_t cap) noexcept nogil
    bool cui_app_screenshot(cui_app *app, void *rgba, int width, int height)

    # ---- identity / per-frame state ---------------------------------------
    struct cui_card_opts:
        int _
        const char *id
        cui_size width
        cui_size height
        float min_width
        float max_width
        float pad
        float pad_x
        float pad_y
        float gap
        cui_dir dir
        cui_align align
        bool wrap
        bool hoverable
        bool muted
        bool selected

    bool cui_card_begin(cui_ctx *ui, const cui_card_opts *opts)
    void cui_card_end(cui_ctx *ui)

    struct cui_scroll_opts:
        int _
        const char *id
        cui_size width
        cui_size height
        bool horizontal
        float pad
        float gap
        bool fade_edges
        cui_color fade_color

    void cui_scroll_begin(cui_ctx *ui, const cui_scroll_opts *opts)
    void cui_scroll_end(cui_ctx *ui)
    void cui_scroll_to(cui_ctx *ui, const char *scroll_id, float y)

    struct cui_split_opts:
        int _
        bool vertical
        float min_first
        float min_second
        cui_size width
        cui_size height

    void cui_split_begin(cui_ctx *ui, const char *id_str, float *ratio,
                         const cui_split_opts *opts)
    void cui_split_next(cui_ctx *ui)
    void cui_split_end(cui_ctx *ui)

    void cui_push_id(cui_ctx *ui, const char *str)
    void cui_push_id_int(cui_ctx *ui, int value)
    void cui_pop_id(cui_ctx *ui)
    void cui_push_disabled(cui_ctx *ui, bool disabled)
    void cui_pop_disabled(cui_ctx *ui)

    bool cui_write_png(const char *path, const void *rgba, int width,
                       int height, int stride)

    # ---- frame clock / redraw ---------------------------------------------
    float cui_dpi_scale(cui_ctx *ui)
    double cui_time(cui_ctx *ui)
    float cui_delta_time(cui_ctx *ui)
    bool cui_needs_redraw(cui_ctx *ui)
    float cui_next_wakeup(cui_ctx *ui)
    void cui_request_redraw(cui_ctx *ui)
    void cui_request_wakeup(cui_ctx *ui, float seconds)

    # ---- containers ---------------------------------------------------------
    struct cui_box:
        int _
        const char *id
        cui_dir dir
        cui_size width
        cui_size height
        float min_width
        float max_width
        float min_height
        float max_height
        float pad
        float pad_x
        float pad_y
        float pad_top
        float pad_right
        float pad_bottom
        float pad_left
        float gap
        int columns
        float min_column_width
        bool wrap
        cui_align align
        cui_justify justify
        cui_color bg
        cui_color border_color
        float border
        float radius
        float radius_tl
        float radius_tr
        float radius_br
        float radius_bl
        cui_elevation elevation
        bool scroll_x
        bool scroll_y
        bool clip
        float opacity
        cui_direction direction

    cui_id cui_box_begin(cui_ctx *ui, const cui_box *opts)
    void cui_box_end(cui_ctx *ui)
    cui_id cui_row_begin(cui_ctx *ui, const cui_box *opts)
    cui_id cui_column_begin(cui_ctx *ui, const cui_box *opts)
    void cui_spacer(cui_ctx *ui)
    void cui_gap(cui_ctx *ui, float size)
    void cui_separator(cui_ctx *ui)

    # ---- text -------------------------------------------------------------
    struct cui_text_opts:
        int _
        cui_font font
        float size
        cui_color color
        cui_text_align align
        bool nowrap
        bool tabular
        bool selectable
        cui_size width
        float line_height
        cui_direction direction

    void cui_text_ex(cui_ctx *ui, const char *text, const cui_text_opts *opts)
    void cui_heading(cui_ctx *ui, const char *text, int level)
    void cui_label(cui_ctx *ui, const char *text)
    void cui_secondary(cui_ctx *ui, const char *text)
    void cui_muted(cui_ctx *ui, const char *text)
    void cui_code(cui_ctx *ui, const char *text)
    void cui_kbd(cui_ctx *ui, const char *keys)
    bool cui_link(cui_ctx *ui, const char *text)
    void cui_icon(cui_ctx *ui, const char *icon, float size, cui_color color)

    # ---- buttons ------------------------------------------------------------
    struct cui_button_opts:
        int _
        cui_button_variant variant
        cui_control_size size
        const char *icon
        const char *icon_right
        bool disabled
        bool loading
        bool full_width
        bool selected
        const char *tooltip
        const char *shortcut
        cui_size width
        cui_color color

    bool cui_button_ex(cui_ctx *ui, const char *label,
                       const cui_button_opts *opts)
    bool cui_icon_button_ex(cui_ctx *ui, const char *icon,
                            const cui_button_opts *opts)

    # ---- selection controls --------------------------------------------------
    struct cui_check_opts:
        int _
        const char *description
        bool disabled
        bool indeterminate

    bool cui_checkbox_ex(cui_ctx *ui, const char *label, bool *value,
                         const cui_check_opts *opts)
    bool cui_switch_ex(cui_ctx *ui, const char *label, bool *value,
                       const cui_check_opts *opts)
    bool cui_radio_ex(cui_ctx *ui, const char *label, int *value, int option,
                      const cui_check_opts *opts)
    bool cui_radio_group(cui_ctx *ui, const char *id, const char **items,
                         int count, int *index)

    struct cui_slider_opts:
        int _
        float step
        bool show_value
        const char *format
        bool disabled
        cui_size width

    bool cui_slider_ex(cui_ctx *ui, const char *label, float *value,
                       float min, float max, const cui_slider_opts *opts)
    bool cui_range_slider(cui_ctx *ui, const char *label, float *lo, float *hi,
                          float min, float max)
    bool cui_rating(cui_ctx *ui, const char *id, int *value, int max)

    struct cui_chip_opts:
        int _
        const char *icon
        bool disabled

    bool cui_chip_ex(cui_ctx *ui, const char *label, bool *selected,
                     const cui_chip_opts *opts)

    # ---- text input -----------------------------------------------------------
    struct cui_input_opts:
        int _
        const char *label
        const char *placeholder
        const char *icon
        const char *hint
        const char *error
        bool password
        bool disabled
        bool clearable
        bool autofocus
        bool read_only
        cui_control_size size
        cui_size width
        float height
        const char *prefix
        const char *suffix

    int cui_input_ex(cui_ctx *ui, const char *id, char *buf, size_t cap,
                     const cui_input_opts *opts)
    int cui_textarea_ex(cui_ctx *ui, const char *id, char *buf, size_t cap,
                        const cui_input_opts *opts)
    int cui_search_ex(cui_ctx *ui, const char *id, char *buf, size_t cap,
                      const cui_input_opts *opts)

    struct cui_number_opts:
        int _
        const char *label
        double step
        int decimals
        bool disabled
        cui_size width
        const char *suffix

    bool cui_number_ex(cui_ctx *ui, const char *id, double *value,
                       double min, double max, const cui_number_opts *opts)

    # ---- select, tabs -----------------------------------------------------------
    struct cui_select_opts:
        int _
        const char *label
        const char *placeholder
        const char **icons
        bool searchable
        bool disabled
        cui_size width

    bool cui_select_ex(cui_ctx *ui, const char *id, const char **items,
                       int count, int *index, const cui_select_opts *opts)

    struct cui_tabs_opts:
        int _
        cui_tabs_variant variant
        const char **icons
        bool full_width

    bool cui_tabs_ex(cui_ctx *ui, const char *id, const char **items, int count,
                     int *index, const cui_tabs_opts *opts)

    # ---- popover / menu -----------------------------------------------------------
    struct cui_menu_opts:
        int _
        const char *icon
        cui_button_variant variant
        cui_placement placement
        float width
        bool icon_only

    struct cui_menu_item_opts:
        int _
        const char *icon
        const char *shortcut
        bool danger
        bool disabled
        bool checked

    bool cui_menu_begin(cui_ctx *ui, const char *label,
                        const cui_menu_opts *opts)
    void cui_menu_end(cui_ctx *ui)
    bool cui_menu_item_ex(cui_ctx *ui, const char *label,
                          const cui_menu_item_opts *opts)
    void cui_menu_separator(cui_ctx *ui)
    void cui_menu_label(cui_ctx *ui, const char *text)
    void cui_tooltip(cui_ctx *ui, const char *text)

    # ---- dialogs / overlays ----------------------------------------------------------
    struct cui_dialog_opts:
        int _
        const char *description
        float width
        bool no_close_button
        bool persistent

    bool cui_dialog_begin(cui_ctx *ui, const char *title, bool *open,
                          const cui_dialog_opts *opts)
    void cui_dialog_end(cui_ctx *ui)
    void cui_dialog_footer_begin(cui_ctx *ui)
    void cui_dialog_footer_end(cui_ctx *ui)

    struct cui_toast_opts:
        int _
        const char *description
        cui_tone tone
        float duration
        const char *action
        bool show_timer

    int cui_toast_ex(cui_ctx *ui, const char *title, const cui_toast_opts *opts)
    bool cui_toast_action_clicked(cui_ctx *ui, int handle)
    void cui_toast_dismiss(cui_ctx *ui, int handle)

    struct cui_alert_opts:
        int _
        const char *description
        cui_tone tone
        const char *icon
        bool dismissible

    bool cui_alert_ex(cui_ctx *ui, const char *title,
                      const cui_alert_opts *opts)

    # ---- feedback ---------------------------------------------------------------
    struct cui_progress_opts:
        int _
        bool indeterminate
        cui_tone tone
        float height
        const char *label
        bool show_value
        cui_size width

    void cui_progress_ex(cui_ctx *ui, float value,
                         const cui_progress_opts *opts)
    void cui_spinner(cui_ctx *ui, float size)
    void cui_skeleton(cui_ctx *ui, cui_size width, float height)

    struct cui_badge_opts:
        int _
        cui_tone tone
        bool dot
        bool solid
        const char *icon
        cui_control_size size

    void cui_badge_ex(cui_ctx *ui, const char *text,
                      const cui_badge_opts *opts)

    # ---- icon macros: Lucide glyphs, expanded by the C preprocessor --------
    const char *CUI_ICON_CHECK
    const char *CUI_ICON_X
    const char *CUI_ICON_PLUS
    const char *CUI_ICON_MINUS
    const char *CUI_ICON_CHEVRON_DOWN
    const char *CUI_ICON_CHEVRON_UP
    const char *CUI_ICON_CHEVRON_LEFT
    const char *CUI_ICON_CHEVRON_RIGHT
    const char *CUI_ICON_CHEVRONS_UP_DOWN
    const char *CUI_ICON_CHEVRONS_LEFT
    const char *CUI_ICON_CHEVRONS_RIGHT
    const char *CUI_ICON_SEARCH
    const char *CUI_ICON_SETTINGS
    const char *CUI_ICON_USER
    const char *CUI_ICON_USERS
    const char *CUI_ICON_HOUSE
    const char *CUI_ICON_BELL
    const char *CUI_ICON_MAIL
    const char *CUI_ICON_CALENDAR
    const char *CUI_ICON_CLOCK
    const char *CUI_ICON_TRASH_2
    const char *CUI_ICON_PENCIL
    const char *CUI_ICON_COPY
    const char *CUI_ICON_CHECK_CHECK
    const char *CUI_ICON_EYE
    const char *CUI_ICON_EYE_OFF
    const char *CUI_ICON_LOCK
    const char *CUI_ICON_UNLOCK
    const char *CUI_ICON_STAR
    const char *CUI_ICON_HEART
    const char *CUI_ICON_INFO
    const char *CUI_ICON_CIRCLE_ALERT
    const char *CUI_ICON_TRIANGLE_ALERT
    const char *CUI_ICON_CIRCLE_CHECK
    const char *CUI_ICON_CIRCLE_X
    const char *CUI_ICON_CIRCLE_HELP
    const char *CUI_ICON_ELLIPSIS
    const char *CUI_ICON_ELLIPSIS_VERTICAL
    const char *CUI_ICON_MENU
    const char *CUI_ICON_PANEL_LEFT
    const char *CUI_ICON_SUN
    const char *CUI_ICON_MOON
    const char *CUI_ICON_MONITOR
    const char *CUI_ICON_DOWNLOAD
    const char *CUI_ICON_UPLOAD
    const char *CUI_ICON_FILE
    const char *CUI_ICON_FOLDER
    const char *CUI_ICON_FOLDER_OPEN
    const char *CUI_ICON_IMAGE
    const char *CUI_ICON_LINK
    const char *CUI_ICON_EXTERNAL_LINK
    const char *CUI_ICON_LOG_OUT
    const char *CUI_ICON_LOG_IN
    const char *CUI_ICON_ARROW_RIGHT
    const char *CUI_ICON_ARROW_LEFT
    const char *CUI_ICON_ARROW_UP
    const char *CUI_ICON_ARROW_DOWN
    const char *CUI_ICON_ARROW_UP_RIGHT
    const char *CUI_ICON_REFRESH_CW
    const char *CUI_ICON_ROTATE_CCW
    const char *CUI_ICON_FILTER
    const char *CUI_ICON_SLIDERS_HORIZONTAL
    const char *CUI_ICON_GRIP_VERTICAL
    const char *CUI_ICON_LAYOUT_DASHBOARD
    const char *CUI_ICON_CHART_BAR
    const char *CUI_ICON_CHART_LINE
    const char *CUI_ICON_CHART_PIE
    const char *CUI_ICON_INBOX
    const char *CUI_ICON_SEND
    const char *CUI_ICON_MESSAGE_SQUARE
    const char *CUI_ICON_BOOKMARK
    const char *CUI_ICON_TAG
    const char *CUI_ICON_ZAP
    const char *CUI_ICON_SPARKLES
    const char *CUI_ICON_SHIELD
    const char *CUI_ICON_CREDIT_CARD
    const char *CUI_ICON_GLOBE
    const char *CUI_ICON_MAP_PIN
    const char *CUI_ICON_PHONE
    const char *CUI_ICON_PLAY
    const char *CUI_ICON_PAUSE
    const char *CUI_ICON_SQUARE_TERMINAL
    const char *CUI_ICON_CODE
    const char *CUI_ICON_TERMINAL
    const char *CUI_ICON_COMMAND
    const char *CUI_ICON_KEYBOARD
    const char *CUI_ICON_SAVE
    const char *CUI_ICON_SHARE_2
    const char *CUI_ICON_CLOUD
    const char *CUI_ICON_DATABASE
    const char *CUI_ICON_SERVER
    const char *CUI_ICON_CPU
    const char *CUI_ICON_WIFI
    const char *CUI_ICON_BATTERY
    const char *CUI_ICON_VOLUME_2
    const char *CUI_ICON_VOLUME_X
    const char *CUI_ICON_MIC
    const char *CUI_ICON_CAMERA
    const char *CUI_ICON_VIDEO
    const char *CUI_ICON_MUSIC
    const char *CUI_ICON_PALETTE
    const char *CUI_ICON_TYPE
    const char *CUI_ICON_BOLD
    const char *CUI_ICON_ITALIC
    const char *CUI_ICON_UNDERLINE
    const char *CUI_ICON_ALIGN_LEFT
    const char *CUI_ICON_LIST
    const char *CUI_ICON_LIST_CHECKS
    const char *CUI_ICON_GRID_3X3
    const char *CUI_ICON_MAXIMIZE_2
    const char *CUI_ICON_MINIMIZE_2
    const char *CUI_ICON_MOVE
    const char *CUI_ICON_ZOOM_IN
    const char *CUI_ICON_ZOOM_OUT
    const char *CUI_ICON_UNDO_2
    const char *CUI_ICON_REDO_2
    const char *CUI_ICON_LOADER_CIRCLE
    const char *CUI_ICON_CIRCLE_DOT
    const char *CUI_ICON_DOT
    const char *CUI_ICON_PLUS_CIRCLE
    const char *CUI_ICON_PACKAGE
    const char *CUI_ICON_BOX
    const char *CUI_ICON_LAYERS
    const char *CUI_ICON_GIT_BRANCH
    const char *CUI_ICON_ACTIVITY
    const char *CUI_ICON_TRENDING_UP
    const char *CUI_ICON_TRENDING_DOWN
    const char *CUI_ICON_DOLLAR_SIGN
    const char *CUI_ICON_SHOPPING_CART
    const char *CUI_ICON_WALLET
    const char *CUI_ICON_BRIEFCASE
    const char *CUI_ICON_BUILDING_2
    const char *CUI_ICON_FLAG
    const char *CUI_ICON_GIFT
    const char *CUI_ICON_AWARD
    const char *CUI_ICON_THUMBS_UP
    const char *CUI_ICON_THUMBS_DOWN
    const char *CUI_ICON_SMILE
    const char *CUI_ICON_AT_SIGN
    const char *CUI_ICON_HASH
    const char *CUI_ICON_PERCENT
    const char *CUI_ICON_PAPERCLIP
    const char *CUI_ICON_PRINTER
    const char *CUI_ICON_SCISSORS
    const char *CUI_ICON_CLIPBOARD
    const char *CUI_ICON_FILE_TEXT
    const char *CUI_ICON_NOTEBOOK_PEN
    const char *CUI_ICON_SQUARE_PEN
    const char *CUI_ICON_BADGE_CHECK
    const char *CUI_ICON_CIRCLE_USER
    const char *CUI_ICON_USER_PLUS
    const char *CUI_ICON_KEY_ROUND
    const char *CUI_ICON_FINGERPRINT
    const char *CUI_ICON_BUG
    const char *CUI_ICON_ROCKET
    const char *CUI_ICON_TARGET
    const char *CUI_ICON_COMPASS
    const char *CUI_ICON_HISTORY
    const char *CUI_ICON_ARCHIVE
    const char *CUI_ICON_CIRCLE
    const char *CUI_ICON_SQUARE_CHECK
    const char *CUI_ICON_SQUARE
    const char *CUI_ICON_SKIP_BACK
    const char *CUI_ICON_SKIP_FORWARD
    const char *CUI_ICON_SHUFFLE
    const char *CUI_ICON_REPEAT
    const char *CUI_ICON_RADIO
    const char *CUI_ICON_AUDIO_LINES
