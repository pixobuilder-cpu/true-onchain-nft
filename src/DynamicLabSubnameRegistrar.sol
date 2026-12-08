// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "openzeppelin-contracts/contracts/token/ERC721/IERC721.sol";
import "openzeppelin-contracts/contracts/utils/Strings.sol";

interface IBasenamesRegistry {
    function setSubnodeRecord(bytes32 node, bytes32 label, address owner, address resolver, uint64 ttl) external;
    function setSubnodeOwner(bytes32 node, bytes32 label, address owner) external returns (bytes32);
}

interface IL2Resolver {
    function setAddr(bytes32 node, address a) external;
}

contract DynamicLabSubnameRegistrar {
    using Strings for uint256;

    IERC721 public immutable nft;
    IBasenamesRegistry public immutable registry;
    IL2Resolver public immutable resolver;
    bytes32 public immutable parentNode;

    event SubnameClaimed(uint256 indexed tokenId, string label, address indexed owner);

    constructor(address _nft, address _registry, address _resolver, bytes32 _parentNode) {
        nft = IERC721(_nft);
        registry = IBasenamesRegistry(_registry);
        resolver = IL2Resolver(_resolver);
        parentNode = _parentNode;
    }

    function claimSubname(uint256 tokenId) external {
        require(nft.ownerOf(tokenId) == msg.sender, "Not token owner");
        string memory labelStr = tokenId.toString();
        bytes32 labelHash = keccak256(bytes(labelStr));
        bytes32 subnode = keccak256(abi.encodePacked(parentNode, labelHash));

        registry.setSubnodeRecord(parentNode, labelHash, address(this), address(resolver), 0);
        resolver.setAddr(subnode, msg.sender);
        registry.setSubnodeOwner(parentNode, labelHash, msg.sender);

        emit SubnameClaimed(tokenId, labelStr, msg.sender);
    }
}
