
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC721} from "forge-std/interfaces/IERC721.sol";

contract MockNFT is IERC721 {
    function safeTransferFrom(address, address, uint256) external payable {}

    function safeTransferFrom(address, address, uint256, bytes calldata) external payable {}

    function transferFrom(
        address,
        address,
        uint256
    ) external payable {}

    function approve(address, uint256) external payable {}

    function setApprovalForAll(address, bool) external {}

    function ownerOf(uint256) external view returns (address) {
        return address(0);
    }

    function getApproved(uint256) external view returns (address) {
        return address(0);
    }

    function isApprovedForAll(address, address) external view returns (bool) {
        return false;
    }

    function balanceOf(address) external pure returns (uint256) {
        return 1;
    }

    function supportsInterface(bytes4) external pure returns (bool) {
        return true;
    }

    function name() external pure returns (string memory) {
        return "Mock NFT";
    }

    function symbol() external pure returns (string memory) {
        return "MOCK";
    }
}

