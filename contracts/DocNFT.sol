// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";


contract DocNFT is ERC721URIStorage, Ownable {
    uint256 private _nextTokenId;

    constructor(address initialOwner)
        ERC721("DocContract", "DOCNFT")
        Ownable(initialOwner)
    {}

    // Função que cria o NFT único. O 'uri' é o link (ex: IPFS) com o PDF do acordo.
    function mintContractNFT(address client, string memory uri) public returns (uint256) {
        uint256 tokenId = _nextTokenId++;
        _safeMint(client, tokenId);
        _setTokenURI(tokenId, uri);
        return tokenId;
    }
}