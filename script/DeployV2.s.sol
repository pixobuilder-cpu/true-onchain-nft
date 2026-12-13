// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/DynamicLabFactory.sol";

contract DeployV2 is Script {
    function run() external {
        vm.startBroadcast();
        DynamicLabFactory factory = new DynamicLabFactory();
        console.log("DynamicLabFactory v2 deployed at:", address(factory));
        vm.stopBroadcast();
    }
}
