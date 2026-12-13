// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract DynamicLabCollection is ERC721, Ownable {
    uint256 public nextTokenId;
    string private _baseTokenURI;
    mapping(uint256 => string) private _customTokenURIs;

    event MetadataUpdate(uint256 _tokenId);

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

    function mintCustom(string calldata tokenURI_) external onlyOwner returns (uint256) {
        require(bytes(tokenURI_).length > 0, "Empty tokenURI");
        uint256 id = nextTokenId++;
        _mint(msg.sender, id);
        _customTokenURIs[id] = tokenURI_;
        emit MetadataUpdate(id);
        return id;
    }

    function mintCustomTo(address to, string calldata tokenURI_) external onlyOwner returns (uint256) {
        require(bytes(tokenURI_).length > 0, "Empty tokenURI");
        uint256 id = nextTokenId++;
        _safeMint(to, id);
        _customTokenURIs[id] = tokenURI_;
        emit MetadataUpdate(id);
        return id;
    }

    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        _requireOwned(tokenId);
        string memory customURI = _customTokenURIs[tokenId];
        if (bytes(customURI).length > 0) {
            return customURI;
        }
        return _baseTokenURI;
    }

    function supportsInterface(bytes4 interfaceId) public view override returns (bool) {
        return interfaceId == 0x49064906 || super.supportsInterface(interfaceId);
    }
}

contract DynamicLabFactory is Ownable {
    uint256 public deployFee = 0.0005 ether;
    address[] public deployedCollections;

    event CollectionDeployed(address indexed creator, address indexed collection, string name, string symbol);
    event DeployFeeUpdated(uint256 newFee);

    constructor() Ownable(msg.sender) {}

    function deployCollection(
        string calldata name_,
        string calldata symbol_,
        string calldata tokenURI_
    ) external payable returns (address) {
        require(msg.value >= deployFee, "Insufficient deploy fee");
        DynamicLabCollection col = new DynamicLabCollection(name_, symbol_, tokenURI_, msg.sender);
        deployedCollections.push(address(col));

        emit CollectionDeployed(msg.sender, address(col), name_, symbol_);

        (bool sent, ) = owner().call{value: msg.value}("");
        require(sent, "Fee transfer failed");

        return address(col);
    }

    function setDeployFee(uint256 newFee) external onlyOwner {
        deployFee = newFee;
        emit DeployFeeUpdated(newFee);
    }

    function totalCollections() external view returns (uint256) {
        return deployedCollections.length;
    }
}
