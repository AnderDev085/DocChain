// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Importação da interface oficial da Chainlink
import "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

contract DocOracle {
    AggregatorV3Interface internal priceFeed;

    /**
     * Ao publicar o contrato na rede de testes (Sepolia), passaremos o endereço oficial 
     * do Oráculo de ETH/USD da Chainlink: 0x694AA1769357215DE4FAC081bf1f309aDC325306
     */
    constructor(address _priceFeedAddress) {
        priceFeed = AggregatorV3Interface(_priceFeedAddress);
    }

    /**
     * Retorna o preço mais recente do Dólar em relação ao ETH.
     * O valor retornado vem com 8 casas decimais.
     */
    function getLatestPrice() public view returns (int256) {
        (
            /* uint80 roundID */,
            int price,
            /* uint startedAt */,
            /* uint timeStamp */,
            /* uint80 answeredInRound */
        ) = priceFeed.latestRoundData();
        
        return price;
    }

    /**
     * Função auxiliar para a sua plataforma: Converte um valor cobrado em Dólares
     * para a quantidade exata de ETH necessária para o pagamento.
     */
    function convertUsdToEth(uint256 usdAmount) public view returns (uint256) {
        uint256 ethPrice = uint256(getLatestPrice());
        // Ajuste matemático de casas decimais entre o padrão Wei e o padrão Chainlink
        return (usdAmount * (10 ** 26)) / ethPrice;
    }
}