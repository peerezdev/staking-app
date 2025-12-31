// SPDX-License-Identifier: LGPL-3.0-only

pragma solidity 0.8.30;

import "forge-std/Test.sol";
import "../src/StakingToken.sol";

contract StakingTokenTest is Test {
    
    StakingToken stakingToken;

    function setUp() public {
        stakingToken = new StakingToken("Staking Token", "STK");
    }

    function testMint() public {
        uint256 _amount = 1 ether;
        vm.startPrank(address(1));
        console.log(address(1));

        console.log(msg.sender);
        vm.stopPrank();

        // Token balance before minting
        uint256 balanceBefore = stakingToken.balanceOf(address(this));

        console.log(msg.sender, address(this));

        console.log("Balance before minting:", balanceBefore);
        assertEq(balanceBefore, 0);

        stakingToken.mint(_amount);

        // Token balance after minting
        uint256 balanceAfter = stakingToken.balanceOf(address(this));

        console.log("Balance after minting:", balanceAfter);
        assertEq(balanceAfter - balanceBefore, _amount);
    }
}