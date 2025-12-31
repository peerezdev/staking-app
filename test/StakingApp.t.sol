// SPDX-License-Identifier: LGPL-3.0-only

pragma solidity 0.8.30;

import "forge-std/Test.sol";
import "../src/StakingToken.sol";
import "../src/StakingApp.sol";
import "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

contract StakingAppTest is Test {

    StakingToken stakingToken;
    StakingApp stakingApp;

    uint256 infinite = 999999999999;

    address owner = vm.addr(1);
    uint256 stakingPeriod = 1;
    uint256 limitStakedAmount = 20;

    address randomUser = vm.addr(2);

    function setUp () public {
        stakingToken = new StakingToken("Staking Token", "STK");
        stakingApp = new StakingApp(address(stakingToken), owner, stakingPeriod, limitStakedAmount);
    }

    function testTokenCorrectlyDeployed() external view {
        assert(address(stakingToken) != address(0));
    }

    function testAppCorrectlyDeployed() external view {
        assert(address(stakingApp) != address(0));
    }

    // TESTS deposit()
    function testDepositWithoutFunds() external {
        vm.startPrank(randomUser);

        IERC20(stakingToken).approve(address(stakingApp), infinite);
        vm.expectRevert();
        stakingApp.deposit(10);

        vm.stopPrank();
    }

    function testDepositMoreThanAllowed() external {
        vm.startPrank(randomUser);

        uint256 limit = stakingApp.limitStakedAmount() + 1;

        stakingToken.mint(100000);
        IERC20(stakingToken).approve(address(stakingApp), infinite);
        vm.expectRevert("Limit to stake surpassed");
        stakingApp.deposit(limit);

        vm.stopPrank();
    }

    function testDepositCorrectly() external {
        vm.startPrank(randomUser);

        stakingToken.mint(100000);
        IERC20(stakingToken).approve(address(stakingApp), infinite);

        uint256 userBalanceInAppBefore = stakingApp.userBalance(randomUser);
        uint256 amountToDeposit = 2;
        stakingApp.deposit(amountToDeposit);
        uint256 userBalanceInAppAfter = stakingApp.userBalance(randomUser);

        assert(userBalanceInAppAfter - userBalanceInAppBefore == amountToDeposit);

        vm.stopPrank();
    }

    function testDepositTwiceSuccesful() external {
        vm.startPrank(randomUser);

        stakingToken.mint(100000);
        IERC20(stakingToken).approve(address(stakingApp), infinite);

        uint256 userBalanceInAppBefore = stakingApp.userBalance(randomUser);
        uint256 amountToDeposit = 2;
        stakingApp.deposit(amountToDeposit);
        stakingApp.deposit(amountToDeposit);

        uint256 userBalanceInAppAfter = stakingApp.userBalance(randomUser);

        assert(userBalanceInAppAfter - userBalanceInAppBefore == amountToDeposit * 2);

        vm.stopPrank();
    }

    function testDepositTwiceFirstSuccessSecondSurpassLimit() external {
        vm.startPrank(randomUser);

        stakingToken.mint(10000);
        IERC20(stakingToken).approve(address(stakingApp), infinite);

        uint256 userBalanceInAppBefore = stakingApp.userBalance(randomUser);
        uint256 amountToDeposit = stakingApp.limitStakedAmount();
        stakingApp.deposit(amountToDeposit);
        uint256 userBalanceInAppAfter = stakingApp.userBalance(randomUser);
        assert(userBalanceInAppAfter - userBalanceInAppBefore == amountToDeposit);
        vm.expectRevert("Limit to stake surpassed");
        stakingApp.deposit(1);

        vm.stopPrank();
    }

    // TESTS withdraw()
    function testWithdrawMoreThanStaked() external {
        vm.startPrank(randomUser);
        
        uint256 amountToWithdraw = 10;
        vm.expectRevert("Insufficient balance");
        stakingApp.withdraw(amountToWithdraw);

        vm.stopPrank();
    }

    function testWithdrawSuccesfully() external {
        vm.startPrank(randomUser);

        stakingToken.mint(100000);
        IERC20(stakingToken).approve(address(stakingApp), infinite);
        
        // First deposit the tokens.
        uint256 userBalanceInAppBefore = stakingApp.userBalance(randomUser);
        uint256 amountToDeposit = stakingApp.limitStakedAmount();
        stakingApp.deposit(amountToDeposit);
        uint256 userBalanceInAppAfter = stakingApp.userBalance(randomUser);
        assert(userBalanceInAppAfter - userBalanceInAppBefore == amountToDeposit);

        // After the deposit we try to withdraw.abi
        userBalanceInAppBefore = stakingApp.userBalance(randomUser);
        uint256 userBalanceTokenBefore = IERC20(stakingToken).balanceOf(randomUser);
        uint256 amountToWithdraw = 3;
        stakingApp.withdraw(amountToWithdraw);
        userBalanceInAppAfter = stakingApp.userBalance(randomUser);
        uint256 userBalanceTokenAfter = IERC20(stakingToken).balanceOf(randomUser);
        assert(userBalanceInAppBefore - userBalanceInAppAfter == amountToWithdraw);
        assert(userBalanceTokenAfter - userBalanceTokenBefore == amountToWithdraw);

        vm.stopPrank();
    }

    //TESTS setLimitStakedAmount()
    function testChangeLimitStakedAmountNotOwner() external {
        vm.startPrank(randomUser);

        vm.expectRevert();
        stakingApp.setlimitStakedAmount(3);

        vm.stopPrank();
    }

    function testChangeLimitStakedAmountSuccess() external {
        vm.startPrank(owner);
        
        stakingApp.setlimitStakedAmount(5);

        vm.stopPrank();
    }

    // TESTS claimRewards()
    function testClaimRewardsWithoutStake() external {
        vm.startPrank(randomUser);

        vm.expectRevert("Not staked tokens");
        stakingApp.claimRewards();

        vm.stopPrank();
    }

    function testClaimRewardsNotEnoughTime() external {
        vm.startPrank(randomUser);

        stakingToken.mint(100000);
        IERC20(stakingToken).approve(address(stakingApp), infinite);

        uint256 userBalanceInAppBefore = stakingApp.userBalance(randomUser);
        uint256 amountToDeposit = 2;
        stakingApp.deposit(amountToDeposit);
        uint256 userBalanceInAppAfter = stakingApp.userBalance(randomUser);

        assert(userBalanceInAppAfter - userBalanceInAppBefore == amountToDeposit);

        vm.expectRevert("Staking period not yet completed");
        stakingApp.claimRewards();

        vm.stopPrank();
    }

    function testClaimRewardsEnoughTimeNotEther() external {
        vm.startPrank(randomUser);

        stakingToken.mint(100000);
        IERC20(stakingToken).approve(address(stakingApp), infinite);

        uint256 userBalanceInAppBefore = stakingApp.userBalance(randomUser);
        uint256 amountToDeposit = 10;
        stakingApp.deposit(amountToDeposit);
        uint256 userBalanceInAppAfter = stakingApp.userBalance(randomUser);

        assert(userBalanceInAppAfter - userBalanceInAppBefore == amountToDeposit);
        vm.warp(block.timestamp + stakingPeriod);
        vm.expectRevert("Transfer failed");
        stakingApp.claimRewards();


        vm.stopPrank();
    }

    function testClaimRewardsSuccessfully() external {
        vm.startPrank(randomUser);
        vm.deal(randomUser, 5 ether);

        (bool success, ) = address(stakingApp).call{value: 1 ether}("");
        assert(success);

        stakingToken.mint(100000);
        IERC20(stakingToken).approve(address(stakingApp), infinite);

        uint256 userBalanceInAppBefore = stakingApp.userBalance(randomUser);
        uint256 amountToDeposit = 10;
        stakingApp.deposit(amountToDeposit);
        uint256 userBalanceInAppAfter = stakingApp.userBalance(randomUser);

        assert(userBalanceInAppAfter - userBalanceInAppBefore == amountToDeposit);

        assert(userBalanceInAppAfter - userBalanceInAppBefore == amountToDeposit);
        vm.warp(block.timestamp + stakingPeriod);
        stakingApp.claimRewards();

        vm.stopPrank();
    }

    // TESTS setStakingToken()
    function testSetStakingTokenNotOwner() external {
        vm.startPrank(randomUser);

        StakingToken stakingTokenB = new StakingToken("StakingToken", "STK");
        vm.expectRevert();
        stakingApp.setStakingToken(address(stakingTokenB));

        vm.stopPrank();
    }

    function testSetStakingTokenSuccess() external {
        vm.startPrank(owner);

        StakingToken stakingTokenB = new StakingToken("StakingToken", "STK");
        stakingApp.setStakingToken(address(stakingTokenB));

        vm.stopPrank();
    }


    // TESTS changeStakingPeriod()
    function testChangeStakingPeriodNotOwner() external {
        vm.startPrank(randomUser);

        uint256 newStakingPeriod = 3;
        vm.expectRevert();
        stakingApp.changeStakingPeriod(newStakingPeriod);

        vm.stopPrank();
    }

    function testChangeStakingPeriodSuccess() external {
        vm.startPrank(owner);

        uint256 newStakingPeriod = 3;
        stakingApp.changeStakingPeriod(newStakingPeriod);

        vm.stopPrank();
    }

}