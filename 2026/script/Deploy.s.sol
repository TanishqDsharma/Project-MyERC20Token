// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/GrantToken.sol";
import "forge-std/Script.sol";

contract Deploy is Script {
    function run() external {
        address actor = msg.sender;
        vm.startBroadcast(actor);
        GrantToken token = new GrantToken();
        vm.stopBroadcast();
    }
}

contract LocalDemo is Script {
    function run() external {
        address actor = msg.sender;
        vm.startBroadcast(actor);
        GrantToken token = new GrantToken();
        token.issue(actor, 100 ether);
        token.delegate(actor);
        token.burn(1 ether);
        VestingWallet wallet = token.vest(actor, 20 ether, 100);
        vm.stopBroadcast();
    }
}
