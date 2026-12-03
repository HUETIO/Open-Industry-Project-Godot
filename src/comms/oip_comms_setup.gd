class_name OIPCommsSetup

const _REQUIRED_METHODS: Array[StringName] = [
	&"get_enable_comms",
	&"get_tag_groups",
	&"clear_tag_groups",
	&"register_tag_group",
]
const _REQUIRED_SIGNALS: Array[StringName] = [
	&"comms_error",
	&"tag_group_initialized",
	&"tag_group_polled",
	&"enable_comms_changed",
]


## Returns true only when the OIPComms GDExtension singleton has finished
## registering its API. On the very first project scan the extension can still
## be initializing while autoloads/plugin docks are created, so callers should
## defer their setup instead of touching OIPComms directly.
static func is_api_ready() -> bool:
	if not ClassDB.class_exists(&"OIPComms"):
		return false
	for method: StringName in _REQUIRED_METHODS:
		if not ClassDB.class_has_method(&"OIPComms", method):
			return false
	for signal_name: StringName in _REQUIRED_SIGNALS:
		if not ClassDB.class_has_signal(&"OIPComms", signal_name):
			return false
	return true


static func validate_tag_property(
	property: Dictionary,
	group_name: String = "tag_group_name",
	groups: String = "tag_groups",
	tag: String = "tag_name"
) -> bool:
	if not is_api_ready():
		return false
	var comms_enabled := OIPComms.get_enable_comms()

	if property.name == "Communications" and property.usage & PROPERTY_USAGE_CATEGORY:
		property.usage = PROPERTY_USAGE_CATEGORY if comms_enabled else PROPERTY_USAGE_NONE
		return true
	elif property.name == "enable_comms":
		property.usage = PROPERTY_USAGE_DEFAULT if comms_enabled else PROPERTY_USAGE_STORAGE
		return true
	elif property.name == group_name:
		property.usage = PROPERTY_USAGE_STORAGE
		return true
	elif property.name == groups:
		property.usage = PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_NO_INSTANCE_STATE if comms_enabled else PROPERTY_USAGE_NONE
		return true
	elif property.name == tag:
		property.usage = PROPERTY_USAGE_DEFAULT if comms_enabled else PROPERTY_USAGE_STORAGE
		return true

	return false


static func default_tag_group(current: String) -> String:
	if current.is_empty() and is_api_ready():
		var groups: Array = OIPComms.get_tag_groups()
		if groups.size() > 0:
			return str(groups[0])
	return current


static func connect_comms(
	node: Node,
	initialized: Callable = Callable(),
	polled: Callable = Callable()
) -> void:
	if not is_api_ready():
		return
	if initialized.is_valid():
		OIPComms.tag_group_initialized.connect(initialized)
	if polled.is_valid():
		OIPComms.tag_group_polled.connect(polled)
	OIPComms.enable_comms_changed.connect(node.notify_property_list_changed)


static func disconnect_comms(
	node: Node,
	initialized: Callable = Callable(),
	polled: Callable = Callable()
) -> void:
	if not is_api_ready():
		return
	if initialized.is_valid():
		OIPComms.tag_group_initialized.disconnect(initialized)
	if polled.is_valid():
		OIPComms.tag_group_polled.disconnect(polled)
	OIPComms.enable_comms_changed.disconnect(node.notify_property_list_changed)
