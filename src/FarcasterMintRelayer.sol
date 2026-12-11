// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IManifesto {
    function mint() external;
    function transferFrom(address from, address to, uint256 tokenId) external;
}

contract FarcasterMintRelayer {
    IManifesto public constant NFT = IManifesto(0x3cd07FC17936c488d58f3A37396f5b05495e25D1);
    uint256 private _lastTokenId;

    function onERC721Received(address, address, uint256 tokenId, bytes calldata) external returns (bytes4) {
        require(msg.sender == address(NFT), "Only Manifesto NFT");
        _lastTokenId = tokenId;
        return this.onERC721Received.selector;
    }

    function mint() external {
        NFT.mint();
        NFT.transferFrom(address(this), msg.sender, _lastTokenId);
    }
}
