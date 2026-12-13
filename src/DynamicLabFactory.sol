// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract DynamicLabCollection is ERC721, Ownable {
    uint256 public nextTokenId;
    string private _baseTokenURI;

    constructor(
        string memory name_,
        string memory symbol_,
        string memory uri_,
        address creator_
    ) ERC721(name_, symbol_) Ownable(creator_) {
        _baseTokenURI = uri_;
        _mint(creator_, nextTokenId++);
    }

    function mint() external onlyOwner returns (uint256) {
        uint256 id = nextTokenId++;
        _mint(msg.sender, id);
        return id;
    }

    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        _requireOwned(tokenId);
        return _baseTokenURI;
    }
}

contract DynamicLabFactory is Ownable {
    uint256 public deployFee = 0.0005 ether;
    address[] public deployedCollections;

    event CollectionDeployed(address indexed creator, address indexed collection, string name, string symbol);

    constructor() Ownable(msg.sender) {}

    function deployCollection(
        string calldata name_,
        string calldata symbol_,
        string calldata tokenURI_
    ) external payable returns (address) {
        require(msg.value >= deployFee, "Insufficient deploy fee");
        DynamicLabCollection col = new DynamicLabCollection(name_, symbol_, tokenURI_, msg.sender);
        deployedCollections.push(address(col));

        (bool sent, ) = owner().call{value: msg.value}("");
        require(sent, "Fee transfer failed");

        emit CollectionDeployed(msg.sender, address(col), name_, symbol_);
        return address(col);
    }

    function setDeployFee(uint256 newFee) external onlyOwner {
        deployFee = newFee;
    }

    function totalCollections() external view returns (uint256) {
        return deployedCollections.length;
    }
}
