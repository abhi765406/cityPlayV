extends TouchScreenButton

var action_name := ""
var label_text := ""

func _ready() -> void:
    # TouchScreenButton emits the assigned InputMap action. Labels are drawn by a child.
    var l := Label.new()
    l.text = label_text
    l.position = Vector2(-12,-15)
    l.add_theme_font_size_override("font_size",24)
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    # TouchScreenButton is not a Control; visual fallback is a simple colored circle.
    var draw_node := Node2D.new()
    draw_node.name = "Visual"
    add_child(draw_node)
