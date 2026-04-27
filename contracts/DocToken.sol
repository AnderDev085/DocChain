// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// Importando o padrão ERC-20 e o controle de acesso da OpenZeppelin
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract DocToken is ERC20, Ownable {
    // Ao fazer o deploy, você define quem será o dono inicial (seu endereço)
    constructor(address initialOwner) 
        ERC20("DocToken", "DOC") 
        Ownable(initialOwner) 
    {
        // Cria 1 milhão de tokens iniciais para você distribuir ou usar nos testes
        _mint(msg.sender, 1000000 * 10 ** decimals());
    }

    // Função para emitir novos tokens, restrita ao dono (útil para recompensas futuras)
    function mint(address to, uint256 amount) public onlyOwner {
        _mint(to, amount);
    }
}