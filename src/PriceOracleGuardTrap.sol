// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITrap} from "../lib/drosera-contracts/interfaces/ITrap.sol";
import {AggregatorV3Interface} from "../lib/@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";

contract PriceOracleGuardTrap is ITrap {
    // These are the addresses of the two price feeds to monitor.
    // On Sepolia, these could be ETH/USD and BTC/USD.
    // IMPORTANT: For testing, these addresses must be replaced with the addresses of the mock contracts.
    AggregatorV3Interface public constant PRICE_FEED_1 = AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306); // ETH/USD on Sepolia
    AggregatorV3Interface public constant PRICE_FEED_2 = AggregatorV3Interface(0x1b44F3514812d835EB1BDB0acB33d3fA3351Ee43); // BTC/USD on Sepolia

    // The percentage deviation threshold that will trigger the trap.
    // This is represented with 2 decimal places, so 100 means 1.00%.
    uint256 public constant DEVIATION_THRESHOLD = 100; // 1%

    function collect() external view override returns (bytes memory) {
        (, int256 price1, , , ) = PRICE_FEED_1.latestRoundData();
        (, int256 price2, , , ) = PRICE_FEED_2.latestRoundData();
        return abi.encode(price1, price2);
    }

    function shouldRespond(bytes[] calldata data) external pure override returns (bool, bytes memory) {
        if (data.length < 2) {
            return (false, "");
        }

        (int256 price1_t0, int256 price2_t0) = abi.decode(data[data.length - 2], (int256, int256));
        (int256 price1_t1, int256 price2_t1) = abi.decode(data[data.length - 1], (int256, int256));

        uint256 deviation1 = _calculateDeviation(price1_t0, price1_t1);
        uint256 deviation2 = _calculateDeviation(price2_t0, price2_t1);

        bool triggered = deviation1 > DEVIATION_THRESHOLD || deviation2 > DEVIATION_THRESHOLD;

        if (triggered) {
            bytes memory responseData = abi.encode(price1_t0, price1_t1, price2_t0, price2_t1, deviation1, deviation2);
            return (true, responseData);
        }

        return (false, "");
    }

    function _calculateDeviation(int256 price_t0, int256 price_t1) internal pure returns (uint256) {
        if (price_t0 == 0) {
            return 0; // Avoid division by zero
        }
        int256 diff = price_t1 > price_t0 ? price_t1 - price_t0 : price_t0 - price_t1;
        // Multiply by 10000 to get 2 decimal places for percentage, then divide by price_t0
        return uint256((diff * 10000) / price_t0);
    }
}
