import { network } from "hardhat";

async function main() {
  const { ethers } = await network.connect();

  const validator = await ethers.getContractAt(
    "CycleValidator",
    "0x5FbDB2315678afecb367f032d93F642f64180aa3"
  );

  // example placeholders
  const tokens = [
    "0xTokenA",
    "0xTokenB",
    "0xTokenC"
  ];

  const pools = [
    "0xPool1",
    "0xPool2",
    "0xPool3"
  ];

  const amountIn = 1000n;
  const minOut = 1001n;

  try {
    const result = await validator.validateCycle(tokens, pools, amountIn, minOut);
    console.log("Profitable:", result);
  } catch (err) {
    console.log("Cycle not profitable or reverted");
  }
}

main().catch((err) => {
  console.error(err);
  process.exitCode = 1;
});