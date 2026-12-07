class_name SceneTransitionItem
extends InteractiveItem

@export_group("Configuración de Navegación")
@export_file("*.tscn") var escena_destino: String
@export_multiline var mensaje_cancelacion: String = "Decidiste quedarte."

## Sobrescribe el procesamiento de la respuesta del diálogo para manejar la bifurcación de navegación.
func _on_respuesta_jugador(aceptado: bool) -> void:
	if aceptado:
		# Rama afirmativa: reproduce el sonido de éxito al confirmar,
		# limpia el diálogo y ejecuta la transición de escena.
		reproducir_sonido(true)
		SignalBusText.limpiar_dialogo.emit()
		_accion_objeto()
	else:
		# Rama negativa: el usuario eligió "No". No se reproduce sonido alguno,
		# emitiendo únicamente la notificación textual de cancelación.
		SignalBusText.mostrar_dialogo.emit(self, mensaje_cancelacion)

## Gestiona la transición hacia el archivo de escena destino añadiéndolo al Node2D hijo de EscenaPrincipal.
func _accion_objeto() -> void:
	if escena_destino.is_empty():
		push_warning("SceneTransitionItem: No se ha asignado una ruta de escena destino válida en el nodo: ", name)
		return

	# Salvaguarda de audio: desacopla temporalmente el reproductor del árbol actual
	# antes de liberar o reemplazar la habitación para que el sonido termine sin cortes.
	if audio_player and audio_player.playing:
		var padre_audio := audio_player.get_parent()
		if padre_audio:
			padre_audio.remove_child(audio_player)
		get_tree().root.add_child(audio_player)
		audio_player.finished.connect(audio_player.queue_free, CONNECT_ONE_SHOT)

	var escena_principal := _obtener_escena_principal()
	var contenedor_2d := _obtener_contenedor_2d_hijo(escena_principal)

	if contenedor_2d:
		var packed_scene := ResourceLoader.load(escena_destino) as PackedScene
		if packed_scene:
			# Limpia hijos previos del contenedor 2D antes de añadir la nueva habitación.
			for hijo in contenedor_2d.get_children():
				hijo.queue_free()

			var nueva_habitacion := packed_scene.instantiate()
			contenedor_2d.add_child(nueva_habitacion)
			SignalBusText.cambiar_habitacion_solicitada.emit(escena_destino)
		else:
			push_error("SceneTransitionItem: No se pudo cargar la escena destino: ", escena_destino)
	else:
		# Fallback si no existe un Node2D hijo directo bajo EscenaPrincipal.
		push_warning("SceneTransitionItem: No se encontró un Node2D hijo directo de EscenaPrincipal; se emite la señal estándar.")
		SignalBusText.cambiar_habitacion_solicitada.emit(escena_destino)

## Localiza el nodo EscenaPrincipal en el árbol de nodos.
func _obtener_escena_principal() -> Node:
	var escena_actual := get_tree().current_scene
	if escena_actual and escena_actual.name == "EscenaPrincipal":
		return escena_actual

	var desde_root := get_tree().root.get_node_or_null("EscenaPrincipal")
	if desde_root:
		return desde_root

	return escena_actual

## Obtiene el primer nodo Node2D que sea hijo directo de escena_principal.
func _obtener_contenedor_2d_hijo(escena_principal: Node) -> Node2D:
	if not escena_principal:
		return null

	for hijo in escena_principal.get_children():
		if hijo is Node2D:
			return hijo as Node2D

	return null
