import { HardhatUserConfig } from "hardhat/config";
import "@nomicfoundation/hardhat-toolbox-mocha-ethers";
import "dotenv/config";
import { NetworkUserConfig } from "hardhat/types/config"; // <-- IMPORTAMOS EL TIPO NECESARIO

// Leemos la clave privada del archivo .env
const privateKey = process.env.SHIBUYA_PRIVATE_KEY;

if (!privateKey) {
  throw new Error("Por favor, define SHIBUYA_PRIVATE_KEY en tu archivo .env");
}

// Creamos la configuración de la red de Shibuya de forma explícita
const shibuyaConfig: NetworkUserConfig = {
  url: "https://evm.shibuya.astar.network",
  chainId: 81,
  accounts: [privateKey],
  type: "http",   // <-- ESTA LÍNEA ES OBLIGATORIA
};

const config: HardhatUserConfig = {
  solidity: "0.8.9",
  networks: {
    shibuya: shibuyaConfig, // <-- Usamos la configuración que acabamos de crear
  },
};

export default config;