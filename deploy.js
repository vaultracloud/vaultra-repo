// scripts/deploy.js
// Deploy VaultraFactory to Base Mainnet or Base Sepolia
//
// Base Mainnet:  npx hardhat run scripts/deploy.js --network base
// Base Sepolia:  npx hardhat run scripts/deploy.js --network base-sepolia

const { ethers } = require("hardhat");

async function main() {
  const [deployer] = await ethers.getSigners();
  const network = await ethers.provider.getNetwork();

  console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
  console.log("  VAULTRA PROTOCOL — ERC-8183");
  console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
  console.log("Network  :", network.name, `(${network.chainId})`);
  console.log("Deployer :", deployer.address);

  const balance = await ethers.provider.getBalance(deployer.address);
  console.log("Balance  :", ethers.formatEther(balance), "ETH");
  console.log("");

  if (balance < ethers.parseEther("0.001")) {
    console.error("❌ Insufficient ETH balance for deployment");
    process.exit(1);
  }

  // Deploy VaultraFactory
  console.log("Deploying VaultraFactory...");
  const Factory = await ethers.getContractFactory("VaultraFactory");
  const factory = await Factory.deploy();
  await factory.waitForDeployment();

  const factoryAddr = await factory.getAddress();
  console.log("✓ VaultraFactory:", factoryAddr);
  console.log("  Tx:", factory.deploymentTransaction()?.hash);

  // Verify deployment with a test vault
  console.log("\nVerifying with test vault...");
  const tx = await factory.deployVault("Genesis Vault", 1, 0);
  const receipt = await tx.wait();
  console.log("✓ Test vault deployed");
  console.log("  Tx:", receipt.hash);
  console.log("  Gas used:", receipt.gasUsed.toString());

  const proof = await factory.ownershipProof(1);
  console.log("  Proof:", proof);

  // Print summary
  const explorer = network.chainId === 8453n
    ? "https://basescan.org"
    : "https://sepolia.basescan.org";

  console.log("");
  console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
  console.log("  DEPLOYMENT COMPLETE");
  console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
  console.log("");
  console.log("📋 Update website/index.html:");
  console.log(`   const FACTORY_ADDR = '${factoryAddr}';`);
  console.log("");
  console.log("🔍 Explorer:");
  console.log(`   ${explorer}/address/${factoryAddr}`);
  console.log("");
  console.log("✅ Verify on Basescan:");
  console.log(`   npx hardhat verify --network ${network.name} ${factoryAddr}`);
}

main().catch((err) => {
  console.error("❌", err.message);
  process.exit(1);
});
