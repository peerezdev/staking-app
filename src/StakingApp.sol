// SPDX-License-Identifier: MIT

pragma solidity 0.8.30;

import "../lib/openzeppelin-contracts/contracts/access/Ownable.sol";
import "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

// Staking fixed amount. Ex: 10 tokens per stake
// Staking reward period. Ex: 1 day


contract StakingApp is Ownable{
    
    // Variables
    address public stakingToken;
    uint256 public stakingPeriod;
    uint256 public limitStakedAmount;

    mapping(address => uint256) public userBalance;
    mapping(address => uint256) public userStakeTimestamp;

    //Events
    event StakedTokens(address _staker, uint256 _amount);
    event Withdrawn(address _staker, uint256 _amount);
    event ChangedStakingPeriod(uint256 _newPeriod);
    event EtherDeposited(uint256 _amount);
    event RewardsClaimed(address _staker, uint256 _amount);


    constructor(address _stakingToken, address _owner, uint256 _stakigPeriod, uint256 _limitStakedAmount) Ownable(_owner) {
        stakingToken = _stakingToken;
        stakingPeriod = _stakigPeriod;
        limitStakedAmount = _limitStakedAmount;
    }

    function deposit(uint256 _amount) external {
        require(userBalance[msg.sender] + _amount <= limitStakedAmount, "Limit to stake surpassed");

        IERC20(stakingToken).transferFrom(msg.sender, address(this), _amount);
        userBalance[msg.sender] += _amount;
        userStakeTimestamp[msg.sender] = block.timestamp;

        emit StakedTokens(msg.sender, _amount);
    }


    function withdraw(uint256 _amount) external {
        require(userBalance[msg.sender] >= _amount, "Insufficient balance");

        userBalance[msg.sender] -= _amount;
        IERC20(stakingToken).transfer(msg.sender, _amount);

        emit Withdrawn(msg.sender, _amount);
    }

    function setlimitStakedAmount(uint256 _limitStakedAmount) external onlyOwner {
        limitStakedAmount = _limitStakedAmount;
    }

    function claimRewards() external {
        require(userBalance[msg.sender] > 0, "Not staked tokens");
        
        // Reward calculation logic to be implemented
        uint256 elapsedTime = block.timestamp - userStakeTimestamp[msg.sender];

        require(elapsedTime >= stakingPeriod, "Staking period not yet completed");

        // update state
        userStakeTimestamp[msg.sender] = block.timestamp;

        // For simplicity, let's say reward is 10% of staked amount
        uint256 reward = (userBalance[msg.sender] * 10) / 100;

        (bool success, ) = msg.sender.call{value: reward}("");
        require(success, "Transfer failed");

        emit RewardsClaimed(msg.sender, reward);
    }


    receive() external payable {
        emit EtherDeposited(msg.value);
    }


    function setStakingToken(address _stakingToken) external onlyOwner {
        stakingToken = _stakingToken;
    }

    function changeStakingPeriod(uint256 _stakingPeriod) external onlyOwner {
        stakingPeriod = _stakingPeriod;

        emit ChangedStakingPeriod(_stakingPeriod);
    }

}