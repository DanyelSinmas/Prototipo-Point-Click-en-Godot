extends Node2D

# Carga tu imagen de la mano (ajusta la ruta según dónde la tengas guardada)
const HAND_CURSOR = preload("res://assets/cursor/ojo/ojo.png")

# Referencia al nodo de la habitación actual (se obtiene o actualiza dinámicamente)
var habitacion_actual: Node = null

func _ready() -> void:
	# 1. Configuramos el cursor de la mano para todo el juego al iniciar la escena principal
	# El último parámetro (Vector2) es el "hotspot" o punto exacto de clic (puedes ajustarlo)
	Input.set_custom_mouse_cursor(HAND_CURSOR, Input.CURSOR_POINTING_HAND, Vector2(4, 2))
	
	# Obtiene el contenedor 2D hijo directo si ya existe una habitación cargada al iniciar
	var contenedor_2d := _obtener_contenedor_2d_hijo()
	if contenedor_2d and contenedor_2d.get_child_count() > 0:
		habitacion_actual = contenedor_2d.get_child(0)
	
	# Nos conectamos a la señal global de cambio de habitación
	SignalBusText.cambiar_habitacion_solicitada.connect(_on_cambiar_habitacion_solicitada)

# Busca el primer hijo directo de tipo Node2D dentro de EscenaPrincipal para alojar habitaciones.
func _obtener_contenedor_2d_hijo() -> Node2D:
	for hijo in get_children():
		if hijo is Node2D:
			return hijo as Node2D
	return null

func _on_cambiar_habitacion_solicitada(ruta_escena: String) -> void:
	if ruta_escena.is_empty():
		return
	
	# 1. Cargamos el archivo de la nueva escena de la habitación
	var nueva_escena_packed = load(ruta_escena)
	if not nueva_escena_packed:
		print("Error: No se pudo cargar la escena: ", ruta_escena)
		return
		
	# 2. Instanciamos la nueva habitación en memoria
	var nueva_habitacion = nueva_escena_packed.instantiate()
	
	# 3. Borramos la habitación anterior de forma segura del juego
	if habitacion_actual and is_instance_valid(habitacion_actual):
		habitacion_actual.queue_free()
		
	# 4. Añadimos la nueva habitación al Node2D hijo directo de EscenaPrincipal (o a self como respaldo)
	var contenedor_2d := _obtener_contenedor_2d_hijo()
	if contenedor_2d:
		for hijo in contenedor_2d.get_children():
			if hijo != habitacion_actual and is_instance_valid(hijo):
				hijo.queue_free()
		contenedor_2d.add_child(nueva_habitacion)
		contenedor_2d.move_child(nueva_habitacion, 0)
	else:
		add_child(nueva_habitacion)
		move_child(nueva_habitacion, 0)
	
	# 5. Actualizamos la referencia de la habitación actual
	habitacion_actual = nueva_habitacion
