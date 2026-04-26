// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Permit} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";

/**
 * @dev Implementation of the Uniswap V2 LP Token logic using OpenZeppelin.
 * Inherits ERC20 and ERC20Permit (EIP-2612).
 */
contract V2ERC20 is ERC20, ERC20Permit {
    // Note: SafeMath is no longer needed in Solidity 0.8+

    constructor() ERC20("V2", "V2") ERC20Permit("V2") {}
}
