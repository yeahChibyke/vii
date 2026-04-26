// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// a modern library for handling binary fixed point numbers (UQ112.112)
library Modern112 {
    // encode a uint112 as a UQ112x112
    // equivalent to: y * 2**112
    function encode(uint112 y) internal pure returns (uint224 z) {
        z = uint224(y) << 112;
    }

    // divide a UQ112x112 by a uint112, returning a UQ112x112
    function uqdiv(uint224 x, uint112 y) internal pure returns (uint224 z) {
        // Since y is a uint112, we cast to uint224 to prevent overflow/division errors
        z = x / uint224(y);
    }
}
