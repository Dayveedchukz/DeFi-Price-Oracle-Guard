# NFT Floor Price Breach Shield - A Drosera Trap

This project is a Proof of Concept for a Drosera trap designed to act as an **NFT Floor Price Breach Shield**. It monitors the floor price of an NFT collection and triggers a response if the price drops below a certain threshold.

## How It Works

The system is built around a core smart contract, `NFTFloorPriceBreachShieldTrap.sol`, which is designed to be deployed and managed by the Drosera network.

1.  **Collection Phase (`collect`)**: The Drosera network periodically calls the `collect` function on the trap. This function reads the latest price and decimals from a hardcoded Chainlink price feed contract. It then returns these values, ABI-encoded.

2.  **Evaluation Phase (`shouldRespond`)**: The Drosera network takes the data from a `collect` call and passes it to the `shouldRespond` function. This function checks if the price is below a predefined `FLOOR_PRICE_THRESHOLD`, adjusted for the decimals of the price feed.

3.  **Triggering a Response**: If the price is below the threshold, the `shouldRespond` function returns `true`. It also returns ABI-encoded data containing the latest price and the adjusted threshold.

4.  **Executing the Response**: When a trigger event occurs, the Drosera network calls the `executeFloorPriceBreachResponse` function on a separate `Response.sol` contract. For this PoC, the response contract simply emits an event, `FloorPriceBreached`, with the detailed price information.

## Contracts

*   `src/NFTFloorPriceBreachShieldTrap.sol`: The main trap contract that implements the `ITrap` interface from Drosera. It contains the core logic for collecting and evaluating price data.
*   `src/Response.sol`: A simple contract that is called by the Drosera network when the trap is triggered. It emits an event with the price information.
*   `src/mocks/MockNFT.sol`: A mock NFT contract for testing purposes.
*   `test/mocks/MockV3Aggregator.sol`: A mock contract for the Chainlink price feed, used for testing purposes.

## Getting Started & Testing

This project uses Foundry for development and testing.

### Prerequisites

*   [Foundry](https://getfoundry.sh/)

### Installation

1.  Clone the repository.
2.  Install the dependencies:
    ```bash
    forge install
    ```

### Testing

To run the tests, use the following command:
```bash
forge test
```

## Drosera Configuration

The `drosera.toml` file contains the configuration for deploying this trap with the Drosera network.

## Proof of Deployment

The following contracts were deployed to the Hoodi network:

### Response Contract

*   **Address:** `0xe716Fb36Cf98f0043179b36e6a67A39D3B304289`
*   **Transaction Hash:** `0x2f33fa0bff1d19525b6050226372daa1084d8ded2ed5e57ef43e542819032234`

### MockNFT Contract

*   **Address:** `0x98aaD23EdC8248D79A91009B5CE110365C2dc7A8`
*   **Transaction Hash:** `0xa8b2ad045f5e01c3f1a8b436b2bd095b89e4e8275a320cd35ae22df46046e9a8`

### MockV3Aggregator Contract

*   **Address:** `0x4Ec50CB353747b2585F9B4b56b53Af756D095300`
*   **Transaction Hash:** `0xcae3556829deea10d36bc8be53a95f323a3019c8adf7189feb0520ebcf9ccb3e`
