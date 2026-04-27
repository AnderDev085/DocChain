// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Importando os padrões da OpenZeppelin
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract DocEscrow is ReentrancyGuard {
    // Referência à moeda oficial da plataforma (DocToken)
    IERC20 public docToken;

    // Estrutura do Acordo de Serviço
    struct Job {
        address client;
        address freelancer;
        uint256 amount;
        bool isCompleted;
        bool isDisputed;
    }

    // Mapping para guardar os contratos (ID do Job -> Dados do Job)
    mapping(uint256 => Job) public jobs;

    // Eventos para o frontend escutar no futuro
    event JobCreated(uint256 indexed jobId, address client, address freelancer, uint256 amount);
    event FundsReleased(uint256 indexed jobId, address freelancer, uint256 amount);
    event DisputeRaised(uint256 indexed jobId);

    // Ao fazer o deploy, você avisa qual é o endereço do DocToken na rede
    constructor(address _tokenAddress) {
        docToken = IERC20(_tokenAddress);
    }

    // Função 1: Cliente deposita os tokens (Staking/Escrow)
    // O modificador 'nonReentrant' impede ataques de loop infinito
    function depositFunds(uint256 _jobId, address _freelancer, uint256 _amount) external nonReentrant {
        require(_amount > 0, "O valor deve ser maior que zero");
        require(jobs[_jobId].client == address(0), "Este servico ja existe");

        // 1. Checks & Effects: Salva os dados ANTES de transferir
        jobs[_jobId] = Job({
            client: msg.sender,
            freelancer: _freelancer,
            amount: _amount,
            isCompleted: false,
            isDisputed: false
        });

        // 2. Interactions: Transfere o dinheiro do cliente para o cofre
        // O cliente precisa ter aprovado o gasto no DocToken antes
        require(docToken.transferFrom(msg.sender, address(this), _amount), "Falha na transferencia");

        emit JobCreated(_jobId, msg.sender, _freelancer, _amount);
    }

    // Função 2: Cliente aprova o serviço e o dinheiro é liberado
    function releaseFunds(uint256 _jobId) external nonReentrant {
        Job storage job = jobs[_jobId];
        
        require(msg.sender == job.client, "Apenas o cliente pode liberar o pagamento");
        require(!job.isCompleted, "O pagamento ja foi liberado");
        require(!job.isDisputed, "O contrato esta em disputa");

        // 1. Effects: Marca como concluído ANTES de mandar o dinheiro
        job.isCompleted = true;

        // 2. Interactions: Transfere do cofre para o Freelancer
        require(docToken.transfer(job.freelancer, job.amount), "Falha na liberacao");

        emit FundsReleased(_jobId, job.freelancer, job.amount);
    }

    // Função 3: Alguma das partes aciona o suporte (DAO) se der problema
    function raiseDispute(uint256 _jobId) external {
        Job storage job = jobs[_jobId];
        require(msg.sender == job.client || msg.sender == job.freelancer, "Apenas as partes podem abrir disputa");
        require(!job.isCompleted, "O contrato ja foi finalizado");
        
        job.isDisputed = true;
        
        emit DisputeRaised(_jobId);
    }
}