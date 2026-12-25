// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/GrantToken.sol";
import "forge-std/Test.sol";

contract Suite is Test {
    address actor = address(0xA11CE);
    GrantToken token;

    function setUp() public {
        vm.startPrank(actor);
        token = new GrantToken();
        vm.stopPrank();
    }

    function testWorkflow() public {
        vm.startPrank(actor);
        token.issue(actor, 100 ether);
        token.delegate(actor);
        token.burn(1 ether);
        VestingWallet wallet = token.vest(actor, 20 ether, 100);
        assertEq(token.getVotes(actor), 99 ether);
        vm.warp(block.timestamp + 50);
        wallet.release(address(token));
        assertEq(token.balanceOf(actor), 109 ether);
        vm.expectRevert();
        token.issue(actor, 1_000_000 ether);
        vm.stopPrank();
    }

    function testFuzzBurn(uint96 n) public {
        vm.startPrank(actor);
        uint256 x = bound(n, 1, 1e24);
        token.issue(actor, x);
        token.burn(x);
        assertEq(token.totalSupply(), 0);
    }

    function invariantAccounting() public view {
        assertTrue(token.totalSupply() <= token.CAP());
    }
}
