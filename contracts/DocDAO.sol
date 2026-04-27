// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Importando a interface do padrão ERC-20 para ler os saldos do DocToken
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract DocDAO {
    // Referência ao token oficial da plataforma (DocToken)
    IERC20 public docToken;

    // Estrutura que guarda os dados de uma disputa
    struct Dispute {
        uint256 jobId;
        uint256 votesForClient;
        uint256 votesForFreelancer;
        bool isResolved;
        mapping(address => bool) hasVoted; // Garante que cada pessoa vote apenas uma vez
    }

    // Mapping para acessar as disputas pelo ID do trabalho
    mapping(uint256 => Dispute) public disputes;

    // Eventos para atualizar a interface do usuário (Frontend)
    event Voted(uint256 indexed jobId, address voter, uint256 weight, bool supportClient);
    event DisputeResolved(uint256 indexed jobId, string winner);

    // No momento do deploy, passamos o endereço do DocToken
    constructor(address _docToken) {
        docToken = IERC20(_docToken);
    }

    // Função para a comunidade votar
    // _supportClient = true (Vota no Cliente) | false (Vota no Freelancer)
    function vote(uint256 _jobId, bool _supportClient) external {
        Dispute storage dispute = disputes[_jobId];
        require(!dispute.isResolved, "A disputa ja foi encerrada");
        require(!dispute.hasVoted[msg.sender], "Voce ja votou nesta disputa");

        // O peso do voto é exatamente a quantidade de tokens DOC que a pessoa possui
        uint256 voterWeight = docToken.balanceOf(msg.sender);
        require(voterWeight > 0, "Voce precisa de tokens DOC para ter poder de voto");

        // Registra que o usuário já votou
        dispute.hasVoted[msg.sender] = true;

        // Computa os votos
        if (_supportClient) {
            dispute.votesForClient += voterWeight;
        } else {
            dispute.votesForFreelancer += voterWeight;
        }

        emit Voted(_jobId, msg.sender, voterWeight, _supportClient);
    }

    // Função para encerrar a votação e declarar o vencedor público
    function resolveDispute(uint256 _jobId) external {
        Dispute storage dispute = disputes[_jobId];
        require(!dispute.isResolved, "A disputa ja esta resolvida");

        dispute.isResolved = true;

        string memory winner;
        if (dispute.votesForClient > dispute.votesForFreelancer) {
            winner = "Cliente";
        } else if (dispute.votesForFreelancer > dispute.votesForClient) {
            winner = "Freelancer";
        } else {
            winner = "Empate";
        }

        emit DisputeResolved(_jobId, winner);
    }
}