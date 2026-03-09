# Part 2 - On-Chain Profitability Validation

## Files
- `contracts/CycleValidator.sol`: Solidity validator contract
- `scripts/deploy.js`: deploy script
- `scripts/validateCycle.js`: validation script

## What it does
The contract accepts:
- `tokens[]`
- `pools[]`
- `amountIn`
- `minOut`

It fetches current reserves from each Uniswap V2-style pool, recomputes the swap cycle hop by hop, and reverts if:
- the path is invalid
- the pool-token mapping is wrong
- the cycle is not profitable
- the final output is below `minOut`

## Install
```bash
npm init -y
npm install --save-dev hardhat @nomicfoundation/hardhat-ethers ethers