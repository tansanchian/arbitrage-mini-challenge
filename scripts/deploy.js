import { network } from "hardhat";

async function main() {
  const { ethers } = await network.connect();

  const validator = await ethers.deployContract("CycleValidator");
  await validator.waitForDeployment();

  console.log("CycleValidator deployed to:", await validator.getAddress());
}

main().catch((err) => {
  console.error(err);
  process.exitCode = 1;
});