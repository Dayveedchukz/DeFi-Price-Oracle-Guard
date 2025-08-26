# Deployment Process

This document outlines the steps to deploy the DeFi Price Oracle Guard trap.

## 1. Compile the Contracts

First, compile the contracts using Foundry:

```bash
forge build
```

## 2. Deploy the Response Contract

The `Response` contract must be deployed to the blockchain before the trap is activated. This is done using Foundry.

```bash
forge create --rpc-url YOUR_RPC_URL --private-key YOUR_PRIVATE_KEY src/Response.sol:Response
```

Replace `YOUR_RPC_URL` with your Ethereum node's RPC URL (e.g., from Infura or Alchemy) and `YOUR_PRIVATE_KEY` with the private key of the deploying account.

After running the command, Foundry will output the address of the newly deployed `Response` contract. **Save this address.**

## 3. Update `drosera.toml`

Next, you need to update the `drosera.toml` file with the address of the `Response` contract you just deployed.

Open `drosera.toml` and replace the placeholder address in `response_contract_address` with the address from the previous step.

## 4. Deploy the Trap with Drosera

The main `PriceOracleGuardTrap` contract is deployed using the Drosera CLI tools. The specific command may vary depending on the version of the Drosera tools you are using, but it will look something like this:

```bash
drosera deploy --config drosera.toml
```

This command will read the configuration from your `drosera.toml` file, deploy the trap contract, and set up the necessary monitoring on the Drosera network.

For the most up-to-date deployment instructions, please refer to the official Drosera documentation at [https://dev.drosera.io/](https://dev.drosera.io/).
