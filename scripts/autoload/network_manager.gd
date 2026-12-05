
extends Node

const DEFAULT_PORT: int = 2456
const MAX_CLIENTS: int = 16

signal connection_status_changed(message: String)

func host_game(port: int = DEFAULT_PORT) -> Error:
    var peer := ENetMultiplayerPeer.new()

    var result := peer.create_server(port, MAX_CLIENTS)

    if result == OK:
        multiplayer.multiplayer_peer = peer
        connection_status_changed.emit("Servidor iniciado")
    else:
        connection_status_changed.emit("Erro ao iniciar servidor")

    return result


func join_game(address: String, port: int = DEFAULT_PORT) -> Error:
    var peer := ENetMultiplayerPeer.new()

    var result := peer.create_client(address, port)

    if result == OK:
        multiplayer.multiplayer_peer = peer
        connection_status_changed.emit("Conectando...")
    else:
        connection_status_changed.emit("Erro na conexão")

    return result


func disconnect_from_game() -> void:
    multiplayer.multiplayer_peer = null
    connection_status_changed.emit("Desconectado")
