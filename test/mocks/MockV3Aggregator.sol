// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {AggregatorV3Interface} from "../../lib/@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";

contract MockV3Aggregator is AggregatorV3Interface {
    int256 public latestAnswer;
    uint80 public latestRoundId;
    uint256 public latestTimestamp;

    constructor(int256 _initialPrice) {
        latestAnswer = _initialPrice;
        latestTimestamp = block.timestamp;
        latestRoundId = 1;
    }

    function setLatestAnswer(int256 _newPrice) public {
        latestAnswer = _newPrice;
        latestTimestamp = block.timestamp;
        latestRoundId++;
    }

    function latestRoundData()
        external
        view
        override
        returns (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        )
    {
        return (latestRoundId, latestAnswer, latestTimestamp, latestTimestamp, latestRoundId);
    }

    function decimals() external pure returns (uint8) {
        return 8;
    }

    function description() external pure returns (string memory) {
        return "Mock Price Feed";
    }

    function version() external pure returns (uint256) {
        return 1;
    }

    function getRoundData(uint80 _roundId)
        external
        view
        returns (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        )
    {
        return (_roundId, latestAnswer, latestTimestamp, latestTimestamp, _roundId);
    }
}
