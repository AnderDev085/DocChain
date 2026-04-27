import hre from "hardhat";

async function main() {
  // Pega apenas a sua conta da MetaMask configurada no .env
  const [deployer] = await hre.ethers.getSigners();

  console.log("--- Iniciando Deploy Oficial na Sepolia ---");
  console.log("Conta publicadora:", deployer.address);

  // 1. Deploy do DocToken (DOC)
  const DocToken = await hre.ethers.getContractFactory("DocToken");
  const docToken = await DocToken.deploy(deployer.address);
  await docToken.waitForDeployment();
  const tokenAddress = await docToken.getAddress();
  console.log("1. DocToken implantado em:", tokenAddress);

  // 2. Deploy do DocNFT
  const DocNFT = await hre.ethers.getContractFactory("DocNFT");
  const docNFT = await DocNFT.deploy(deployer.address);
  await docNFT.waitForDeployment();
  console.log("2. DocNFT implantado em:", await docNFT.getAddress());

  // 3. Deploy do DocEscrow
  const DocEscrow = await hre.ethers.getContractFactory("DocEscrow");
  const docEscrow = await DocEscrow.deploy(tokenAddress);
  await docEscrow.waitForDeployment();
  console.log("3. DocEscrow implantado em:", await docEscrow.getAddress());

  // 4. Deploy da DocDAO
  const DocDAO = await hre.ethers.getContractFactory("DocDAO");
  const docDAO = await DocDAO.deploy(tokenAddress);
  await docDAO.waitForDeployment();
  console.log("4. DocDAO implantado em:", await docDAO.getAddress());

  console.log("\n--- Deploy Concluído com Sucesso! ---");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});