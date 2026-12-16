extends CanvasLayer
## Depth-of-field fallback for the Compatibility renderer (web), where CameraAttributes
## blur does nothing. One full-screen pass under the HUD; never added on Lite devices.

const Lite := preload("res://scripts/lite.gd")
const SHADER := preload("res://shaders/web_tilt_shift.gdshader")

static func attach(parent: Node) -> void:
	if Lite.on() or RenderingServer.get_current_rendering_method() != "gl_compatibility":
		return
	parent.add_child(new())

func _init() -> void:
	name = "WebDepthBlur"
	layer = -1  # above the 3D world, below every HUD layer
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = SHADER
	rect.material = material
	add_child(rect)
