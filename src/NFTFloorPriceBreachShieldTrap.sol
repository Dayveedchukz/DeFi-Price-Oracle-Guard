// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITrap} from "../lib/drosera-contracts/interfaces/ITrap.sol";
import {AggregatorV3Interface} from "../lib/@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";
import {IERC721} from "../lib/forge-std/src/interfaces/IERC721.sol";

contract NFTFloorPriceBreachShieldTrap is ITrap {
    // The Chainlink price feed for the NFT floor price
    AggregatorV3Interface public immutable PRICE_FEED;

    // The floor price threshold that triggers the trap.
    // The price is represented with 8 decimal places.
    uint256 public constant FLOOR_PRICE_THRESHOLD = 100 * 1e8; // 100 USD

    constructor() {
        PRICE_FEED = AggregatorV3Interface(
            0x4Ec50CB353747b2585F9B4b56b53Af756D095300
        ); // MockV3Aggregator
    }

    function collect() external view override returns (bytes memory) {
        (, int256 price, , , ) = PRICE_FEED.latestRoundData();
        uint8 decimals = PRICE_FEED.decimals();
        return abi.encode(price, decimals);
    }

    function shouldRespond(
        bytes[] calldata data
    ) external pure override returns (bool, bytes memory) {
        if (data.length < 1) {
            return (false, bytes(""));
        }

        (int256 latestPrice, uint8 decimals) = abi.decode(
            data[0],
            (int256, uint8)
        );

        uint256 adjustedFloorPrice = FLOOR_PRICE_THRESHOLD * (10**decimals) / 1e8;

        bool triggered = latestPrice < int256(adjustedFloorPrice);

        if (triggered) {
            bytes memory responseData = abi.encode(
                latestPrice,
                adjustedFloorPrice
            );
            return (true, responseData);
        }

        return (false, bytes(""));
    }
}
