// SPDX-License-Identifier: MIT
pragma solidity ^0.8.9;

/**
 * @title RealityChain
 * @dev Contrato para una DAO de votación de opinión pública.
 */
contract RealityChain {

    // Estructura para definir una opción de voto (ej: un artista, un deportista)
    struct Option {
        uint id;
        string name;
        uint voteCount;
    }

    // Estructura para definir una votación completa (ej: "¿Quién debe ser eliminado?")
    struct Poll {
        uint id;
        string name;
        string description;
        address creator;
        bool isOpen;
        Option[] options;
    }

    // Mapeo para guardar todas las votaciones por su ID.
    // 'public' crea una función 'getter' automática para que podamos leer las votaciones.
    mapping(uint => Poll) public polls;

    // Contador para generar IDs únicos para cada nueva votación.
    uint public nextPollId;

    // Eventos: notifican a nuestra aplicación frontend cuando algo importante ocurre en el contrato.
    event PollCreated(uint pollId, string name, address indexed creator);
    event Voted(uint pollId, uint optionId, address indexed voter);

    /**
     * @dev Crea una nueva votación.
     * @param _name El título de la votación (ej: "Mejor luchador de la noche").
     * @param _description Una breve descripción de la votación.
     * @param _optionNames Un array con los nombres de las opciones (ej: ["Luchador A", "Luchador B"]).
     */
    function createPoll(
        string memory _name,
        string memory _description,
        string[] memory _optionNames
    ) public {
        require(bytes(_name).length > 0, "El nombre no puede estar vacio");
        require(_optionNames.length > 1, "Se necesitan al menos 2 opciones");

        // Obtenemos el ID para esta nueva votación
        uint pollId = nextPollId;

        // Creamos la nueva votación en memoria (temporalmente)
        Poll storage newPoll = polls[pollId];
        newPoll.id = pollId;
        newPoll.name = _name;
        newPoll.description = _description;
        newPoll.creator = msg.sender; // msg.sender es la dirección de la billetera que llama a esta función
        newPoll.isOpen = true;

        // Añadimos las opciones a la votación
        for (uint i = 0; i < _optionNames.length; i++) {
            newPoll.options.push(Option({
                id: i,
                name: _optionNames[i],
                voteCount: 0
            }));
        }

        // Incrementamos el contador para la siguiente votación
        nextPollId++;

        // Emitimos el evento para notificar al exterior que se creó una votación
        emit PollCreated(pollId, _name, msg.sender);
    }

    /**
     * @dev Emite un voto para una opción en una votación específica.
     * La función es 'payable', lo que significa que puede recibir ASTR.
     * @param _pollId El ID de la votación.
     * @param _optionId El ID de la opción por la que se vota.
     */
    function vote(uint _pollId, uint _optionId) public payable {
        // 'require' es una condición. Si no se cumple, la transacción falla.
        require(msg.value > 0, "Se requiere al menos 1 wei de ASTR para votar");
        require(_pollId < nextPollId, "La votacion no existe");
        
        Poll storage currentPoll = polls[_pollId];
        require(currentPoll.isOpen, "La votacion esta cerrada");
        require(_optionId < currentPoll.options.length, "La opcion no es valida");

        // Incrementamos el contador de votos para la opción seleccionada
        currentPoll.options[_optionId].voteCount++;

        // Emitimos el evento para notificar que alguien ha votado
        emit Voted(_pollId, _optionId, msg.sender);
    }

    /**
     * @dev Cierra una votación para que ya no se puedan recibir más votos.
     * Solo el creador de la votación puede cerrarla.
     * @param _pollId El ID de la votación a cerrar.
     */
    function closePoll(uint _pollId) public {
        require(_pollId < nextPollId, "La votacion no existe");
        Poll storage currentPoll = polls[_pollId];
        require(currentPoll.creator == msg.sender, "Solo el creador puede cerrar la votacion");
        
        currentPoll.isOpen = false;
    }

    /**
     * @dev Obtiene los detalles de una votación específica.
     * Es una función 'view', lo que significa que solo lee datos y no cuesta gas.
     */
    function getPollDetails(uint _pollId) public view returns (
        uint id,
        string memory name,
        string memory description,
        address creator,
        bool isOpen,
        uint optionCount
    ) {
        require(_pollId < nextPollId, "La votacion no existe");
        Poll storage p = polls[_pollId];
        return (p.id, p.name, p.description, p.creator, p.isOpen, p.options.length);
    }

    /**
     * @dev Obtiene los detalles de una opción específica dentro de una votación.
     */
    function getPollOption(uint _pollId, uint _optionId) public view returns (
        uint id,
        string memory name,
        uint voteCount
    ) {
        require(_pollId < nextPollId, "La votacion no existe");
        Poll storage p = polls[_pollId];
        require(_optionId < p.options.length, "La opcion no es valida");
        Option storage o = p.options[_optionId];
        return (o.id, o.name, o.voteCount);
    }
}