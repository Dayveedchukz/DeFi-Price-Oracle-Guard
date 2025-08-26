// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {PriceOracleGuardTrap} from "../src/PriceOracleGuardTrap.sol";
import {Response} from "../src/Response.sol";
import {MockV3Aggregator} from "./mocks/MockV3Aggregator.sol";
import {AggregatorV3Interface} from "../../lib/@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";

contract PriceOracleGuardTrapTest is Test {
    // NOTE: This test suite is designed to run against a fork of the Sepolia testnet.
    // To run it, you need to configure your foundry.toml to include an RPC URL for Sepolia
    // and run the tests with `forge test --fork-url <your_sepolia_rpc_url> --force`.
    // Without forking, some tests will fail as they interact with live contracts on Sepolia.

    PriceOracleGuardTrap public trap;
    AggregatorV3Interface public priceFeed1;
    AggregatorV3Interface public priceFeed2;

    function setUp() public {
        trap = new PriceOracleGuardTrap();
        priceFeed1 = AggregatorV3Interface(trap.PRICE_FEED_1());
        priceFeed2 = AggregatorV3Interface(trap.PRICE_FEED_2());
    }

    function test_CollectReturnsCurrentPrices() public {
        bytes memory collectedData = trap.collect();
        (int256 price1, int256 price2) = abi.decode(collectedData, (int256, int256));

        (, int256 expectedPrice1, , , ) = priceFeed1.latestRoundData();
        (, int256 expectedPrice2, , , ) = priceFeed2.latestRoundData();

        assertEq(price1, expectedPrice1, "Price 1 from collect should match price feed");
        assertEq(price2, expectedPrice2, "Price 2 from collect should match price feed");
    }

    function test_ShouldRespond_False_WhenNoDeviation() public {
        bytes[] memory data = new bytes[](2);
        data[0] = trap.collect();
        // Mine a block to ensure timestamp changes, but prices shouldn't change much
        vm.roll(block.number + 1);
        data[1] = trap.collect();

        (bool should, ) = trap.shouldRespond(data);
        assertFalse(should, "Should not respond when there is no significant price deviation");
    }

    function test_ShouldRespond_True_WhenPriceDeviates() public {
        bytes[] memory data = new bytes[](2);
        (int256 price1_t0, int256 price2_t0) = (2000e8, 30000e8);
        data[0] = abi.encode(price1_t0, price2_t0);

        // Simulate a 2% price increase in price1
        int256 price1_t1 = price1_t0 * 102 / 100;
        int256 price2_t1 = price2_t0;
        data[1] = abi.encode(price1_t1, price2_t1);

        (bool should, bytes memory responseData) = trap.shouldRespond(data);
        assertTrue(should, "Should respond when price deviates beyond threshold");

        (int256 p1_t0, int256 p1_t1, int256 p2_t0, int256 p2_t1, uint256 dev1, uint256 dev2) = abi.decode(responseData, (int256, int256, int256, int256, uint256, uint256));

        assertEq(p1_t0, price1_t0);
        assertEq(p1_t1, price1_t1);
        assertEq(p2_t0, price2_t0);
        assertEq(p2_t1, price2_t1);
        assertTrue(dev1 > trap.DEVIATION_THRESHOLD());
        assertTrue(dev2 == 0);
    }
}
