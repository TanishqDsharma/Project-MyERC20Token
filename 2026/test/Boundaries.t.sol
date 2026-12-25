// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/GrantToken.sol";
import "forge-std/Test.sol";

contract Boundaries is Test {
    address actor = address(0xA11CE);
    GrantToken token;

    function setUp() public {
        vm.startPrank(actor);
        token = new GrantToken();
        vm.stopPrank();
    }

    function testGrantTerms() public {
        assertEq(token.nonces(actor), 0);
        vm.startPrank(actor);
        vm.expectRevert();
        token.vest(actor, 1, 0);
        vm.expectRevert();
        token.vest(actor, 0, 1);
        vm.stopPrank();
        vm.expectRevert();
        token.issue(actor, 1);
    }
}
