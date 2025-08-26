# DeFi Price Oracle Guard - A Drosera Trap

This project is a Proof of Concept for a Drosera trap designed to act as a **DeFi Price Oracle Guard**. I've built this to monitor the prices from two different Chainlink price feed oracles and trigger a response if there's a significant deviation between them in a short period. This can be a crucial safety mechanism to detect oracle manipulation, de-pegging events, or other market anomalies.

## How It Works

The system is built around a core smart contract, `PriceOracleGuardTrap.sol`, which is designed to be deployed and managed by the Drosera network.

1.  **Collection Phase (`collect`)**: The Drosera network periodically calls the `collect` function on the trap. This function reads the latest prices from two hardcoded Chainlink price feed contracts (e.g., ETH/USD and BTC/USD on the Sepolia testnet). It then returns these two prices, ABI-encoded.

2.  **Evaluation Phase (`shouldRespond`)**: The Drosera network takes the data from two consecutive `collect` calls and passes them to the `shouldRespond` function. This function calculates the percentage deviation for each price feed between the two data points.

3.  **Triggering a Response**: If the price deviation of *either* of the two oracles exceeds a predefined `DEVIATION_THRESHOLD` (currently set to 1%), the `shouldRespond` function returns `true`. It also returns ABI-encoded data containing the prices before and after the deviation, and the calculated deviation percentages.

4.  **Executing the Response**: When a trigger event occurs, the Drosera network calls the `executeResponse` function on a separate `Response.sol` contract. For this PoC, the response contract simply emits an event, `PriceDeviationCaught`, with the detailed price information. In a real-world scenario, this could trigger more complex actions like pausing a contract, notifying administrators, or executing a protective trade.

## Contracts

*   `src/PriceOracleGuardTrap.sol`: The main trap contract that implements the `ITrap` interface from Drosera. It contains the core logic for collecting and evaluating price data.
*   `src/Response.sol`: A simple contract that is called by the Drosera network when the trap is triggered.
*   `test/mocks/MockV3Aggregator.sol`: A mock contract for the Chainlink price feed, used for testing purposes.

## Getting Started & Testing

This project uses Foundry for development and testing.

### Prerequisites

*   [Foundry](https://getfoundry.sh/)
*   [Node.js](https://nodejs.org/en/) and [npm](https://www.npmjs.com/)

### Installation

1.  Clone the repository.
2.  Install the dependencies:
    ```bash
    npm install @chainlink/contracts drosera-contracts forge-std
    ```

### Testing

I've set up the tests to be as robust as possible given the constraint of hardcoded addresses in the main contract.

There are two main test scenarios:

1.  **Unit Testing the Logic**: One of the tests (`test_ShouldRespond_True_WhenPriceDeviates`) is a self-contained unit test. It manually crafts the input data to simulate a price deviation and verifies that the `shouldRespond` function behaves as expected. This test can be run without any special setup:
    ```bash
    forge test
    ```

2.  **Integration Testing with a Fork**: The other tests are designed to run against a fork of the Sepolia testnet. This allows the trap to interact with the *actual* Chainlink price feed contracts that are hardcoded in the `PriceOracleGuardTrap.sol` contract. To run these tests, you'll need to:
    *   Get a Sepolia RPC URL from a provider like Infura or Alchemy.
    *   Run the tests with the `--fork-url` flag:
        ```bash
        forge test --fork-url YOUR_SEPOLIA_RPC_URL --force
        ```

This approach ensures that the core logic is easily testable while also providing a way to verify the integration with live on-chain contracts.

## Drosera Configuration

The `drosera.toml` file contains the configuration for deploying this trap with the Drosera network. You'll need to replace the placeholder addresses with your own owner address and the addresses of the deployed contracts.

---

I'm excited to see this Price Oracle Guard in action. It represents a simple yet powerful way to enhance the security and reliability of DeFi protocols that depend on price oracles.