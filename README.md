# Staking App

ERC20 token staking system with ETH rewards implemented in Solidity.

## 📋 Description

This project implements a decentralized staking system where users can deposit ERC20 tokens and receive ETH rewards after completing a defined staking period. The project includes two main contracts:

- **StakingApp**: Main contract that manages staking, withdrawals, and reward distribution
- **StakingToken**: Simple ERC20 token used for staking (with public minting function)

## ✨ Features

- ✅ ERC20 token staking
- ✅ Maximum staking amount limit per user
- ✅ Configurable staking period
- ✅ 10% ETH rewards on staked amount
- ✅ Token withdrawal at any time
- ✅ Centralized administration via Ownable
- ✅ Events for operation tracking

## 🏗️ Contract Architecture

### StakingApp.sol

Main contract that handles staking logic:

**State Variables:**
- `stakingToken`: Address of the ERC20 token accepted for staking
- `stakingPeriod`: Minimum staking period to claim rewards
- `limitStakedAmount`: Maximum amount each user can stake
- `userBalance`: Mapping of staked balances per user
- `userStakeTimestamp`: Mapping of last stake/claim timestamps per user

**Main Functions:**

```solidity
function deposit(uint256 _amount) external
```
Allows users to deposit tokens for staking. Requires prior token approval.

```solidity
function withdraw(uint256 _amount) external
```
Allows withdrawal of staked tokens at any time.

```solidity
function claimRewards() external
```
Claims ETH rewards (10% of staked balance) after completing the staking period.

**Admin Functions (onlyOwner):**
- `setStakingToken(address)`: Changes the staking token
- `changeStakingPeriod(uint256)`: Modifies the staking period
- `setlimitStakedAmount(uint256)`: Adjusts the staking limit per user

### StakingToken.sol

Simple ERC20 token with public minting capability:

```solidity
function mint(uint256 _amount) external
```
Allows any user to mint tokens (useful for testing and development).

## 📝 Events

| Event | Description |
|-------|-------------|
| `StakedTokens(address, uint256)` | Emitted when a user deposits tokens |
| `Withdrawn(address, uint256)` | Emitted when a user withdraws tokens |
| `RewardsClaimed(address, uint256)` | Emitted when rewards are claimed |
| `ChangedStakingPeriod(uint256)` | Emitted when owner changes the period |
| `EtherDeposited(uint256)` | Emitted when ETH is deposited to the contract |

## 🛠️ Technologies Used

- **Solidity**: 0.8.30
- **Foundry**: Development framework
- **OpenZeppelin Contracts**: Security standards (ERC20, Ownable)