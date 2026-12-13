// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/DynamicLabFactory.sol";

contract DynamicLabFactoryTest is Test {
    DynamicLabFactory factory;
    address factoryOwner = address(0xA11CE);
    address creator = address(0xB0B);
    address attacker = address(0xBAD);

    receive() external payable {}

    function setUp() public {
        vm.prank(factoryOwner);
        factory = new DynamicLabFactory();
        vm.deal(creator, 1 ether);
        vm.deal(attacker, 1 ether);
    }

    function testDeployAndMintCustom() public {
        vm.startPrank(creator);
        address colAddr = factory.deployCollection{value: 0.0005 ether}(
            "DynamicLab Synth",
            "DLS",
            "data:application/json;base64,defaultTrack"
        );
        DynamicLabCollection col = DynamicLabCollection(colAddr);

        // Token 0 créé au déploiement -> URI par défaut
        assertEq(col.ownerOf(0), creator);
        assertEq(col.tokenURI(0), "data:application/json;base64,defaultTrack");

        // Token 1 via mint() -> URI par défaut
        uint256 id1 = col.mint();
        assertEq(id1, 1);
        assertEq(col.tokenURI(1), "data:application/json;base64,defaultTrack");

        // Token 2 via mintCustom() -> URI personnalisée
        uint256 id2 = col.mintCustom("data:application/json;base64,trackTwoCustom");
        assertEq(id2, 2);
        assertEq(col.tokenURI(2), "data:application/json;base64,trackTwoCustom");
        assertTrue(col.supportsInterface(0x49064906));
        vm.stopPrank();
    }

    function testRevertUnauthorizedMintCustom() public {
        vm.prank(creator);
        address colAddr = factory.deployCollection{value: 0.0005 ether}("Test", "TST", "uri0");
        DynamicLabCollection col = DynamicLabCollection(colAddr);

        vm.prank(attacker);
        vm.expectRevert();
        col.mintCustom("data:application/json;base64,hack");
    }

    function testRevertEmptyURIAndNonExistentToken() public {
        vm.startPrank(creator);
        address colAddr = factory.deployCollection{value: 0.0005 ether}("Test", "TST", "uri0");
        DynamicLabCollection col = DynamicLabCollection(colAddr);

        vm.expectRevert("Empty tokenURI");
        col.mintCustom("");

        vm.expectRevert();
        col.tokenURI(99);
        vm.stopPrank();
    }
}
