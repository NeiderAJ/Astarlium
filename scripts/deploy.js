// Importamos el módulo 'hre' (Hardhat Runtime Environment) usando la sintaxis moderna
import hre from "hardhat";

async function main() {
  console.log("Preparando para desplegar el contrato RealityChain...");

  // Obtenemos la cuenta que va a desplegar el contrato
  const [deployer] = await hre.ethers.getSigners();
  console.log("Desplegando contratos con la cuenta:", deployer.address);

  // Obtenemos el artefacto del contrato
  const RealityChain = await hre.ethers.getContractFactory("RealityChain");

  // Enviamos la transacción para desplegar el contrato
  const realityChainContract = await RealityChain.deploy();

  // Esperamos a que la transacción se mine
  // En las versiones modernas de ethers.js, 'deployed()' está obsoleto. 
  // La propia llamada a deploy() ya devuelve una promesa que se resuelve cuando está desplegado.
  // Sin embargo, para estar seguros, esperamos la confirmación de la transacción.
  await realityChainContract.waitForDeployment();

  console.log("🎉 Contrato 'RealityChain' desplegado exitosamente!");
  console.log("📄 Dirección del contrato:", await realityChainContract.getAddress());
}

// Patrón recomendado para manejar errores
main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});