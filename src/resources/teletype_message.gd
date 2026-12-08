class_name TeletypeMessage
extends Resource
## Data definition of one teletype printout (src/resources/teletype/<message_id>.tres).

@export var message_id: String = ""
@export var header: String = ""
@export_multiline var text: String = ""
