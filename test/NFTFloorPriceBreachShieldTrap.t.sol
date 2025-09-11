// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {NFTFloorPriceBreachShieldTrap} from "../src/NFTFloorPriceBreachShieldTrap.sol";
import {AggregatorV3Interface} from "../lib/@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";

contract NFTFloorPriceBreachShieldTrapTest is Test {
    NFTFloorPriceBreachShieldTrap public trap;

    // Corresponds to the 8 decimals of the mock price feed
    uint256 constant INITIAL_PRICE = 200 * 1e8; // 200 USD
    address constant PRICE_FEED_ADDRESS = 0x4Ec50CB353747b2585F9B4b56b53Af756D095300;

    function setUp() public {
        trap = new NFTFloorPriceBreachShieldTrap();

        // Define the expected call data (function selector for latestRoundData)
        bytes memory expectedCallLatestRound = abi.encodeWithSelector(AggregatorV3Interface.latestRoundData.selector);
        bytes memory expectedCallDecimals = abi.encodeWithSelector(AggregatorV3Interface.decimals.selector);

        // Mock the return value for the call to the oracle
        vm.mockCall(
            PRICE_FEED_ADDRESS,
            expectedCallLatestRound,
            abi.encode(1, int256(INITIAL_PRICE), 2, 3, 4) // roundId, answer, startedAt, updatedAt, answeredInRound
        );

        // Mock the return value for the call to decimals
        vm.mockCall(
            PRICE_FEED_ADDRESS,
            expectedCallDecimals,
            abi.encode(8) // decimals
        );
    }

    function test_CollectReturnsCurrentPriceAndDecimals() public view {
        bytes memory collectedData = trap.collect();
        (int256 price, uint8 decimals) = abi.decode(collectedData, (int256, uint8));

        assertEq(price, int256(INITIAL_PRICE), "Price from collect should match mock price feed");
        assertEq(decimals, 8, "Decimals from collect should match mock price feed");
    }

    function test_ShouldRespond_False_WhenPriceIsAboveThreshold() public view {
        // Price is initially 200, threshold is 100. Should not respond.
        bytes[] memory data = new bytes[](1);
        data[0] = trap.collect();

        (bool should, ) = trap.shouldRespond(data);
        assertFalse(should, "Should not respond when price is above threshold");
    }

    function test_ShouldRespond_True_WhenPriceIsBelowThreshold() public {
        // Set the price to be below the threshold
        int256 newPrice = 90 * 1e8; // 90 USD

        // Define the expected call data (function selector for latestRoundData)
        bytes memory expectedCall = abi.encodeWithSelector(AggregatorV3Interface.latestRoundData.selector);

        // Mock the return value for the call to the oracle with the new price
        vm.mockCall(
            PRICE_FEED_ADDRESS,
            expectedCall,
            abi.encode(2, newPrice, 3, 4, 5) // roundId, answer, startedAt, updatedAt, answeredInRound
        );

        bytes[] memory data = new bytes[](1);
        data[0] = trap.collect();

        (bool should, bytes memory responseData) = trap.shouldRespond(data);
        assertTrue(should, "Should respond when price is below threshold");

        (int256 latestPrice, uint256 adjustedFloorPrice) = abi.decode(responseData, (int256, uint256));

        assertEq(latestPrice, newPrice);
        assertEq(adjustedFloorPrice, trap.FLOOR_PRICE_THRESHOLD());
    }
}