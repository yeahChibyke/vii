// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IV2Factory} from "./interfaces/IV2Factory.sol";
import {V2Pair} from "./V2Pair.sol";

contract V2Factory is IV2Factory {
    address public feeTo;
    address public feeToSetter;

    // Mapping to find pair address by tokens: getPair[tokenA][tokenB]
    mapping(address => mapping(address => address)) public getPair;
    address[] public allPairs;

    constructor(address _feeToSetter) {
        feeToSetter = _feeToSetter;
    }

    function allPairsLength() external view returns (uint256) {
        return allPairs.length;
    }

    /**
     * @dev Deploys a new Pair contract for tokenA and tokenB using CREATE2.
     */
    function createPair(address tokenA, address tokenB) external returns (address pair) {
        require(tokenA != tokenB, "V2: IDENTICAL_ADDRESSES");

        // Sort tokens to ensure a unique pair address regardless of input order
        (address token0, address token1) = tokenA < tokenB ? (tokenA, tokenB) : (tokenB, tokenA);
        require(token0 != address(0), "V2: ZERO_ADDRESS");
        require(getPair[token0][token1] == address(0), "V2: PAIR_EXISTS");

        // Create a salt for CREATE2 based on the token addresses
        bytes32 salt = keccak256(abi.encodePacked(token0, token1));

        // Deploy the contract using the new 'salt' keyword (Solidity 0.8+ native CREATE2)
        pair = address(new V2Pair{salt: salt}());

        // Initialize the pair with token addresses
        V2Pair(pair).initialize(token0, token1);

        // Store the pair address in the mapping (both ways) and array
        getPair[token0][token1] = pair;
        getPair[token1][token0] = pair;
        allPairs.push(pair);

        emit PairCreated(token0, token1, pair, allPairs.length);
    }

    function setFeeTo(address _feeTo) external {
        require(msg.sender == feeToSetter, "V2: FORBIDDEN");
        feeTo = _feeTo;
    }

    function setFeeToSetter(address _feeToSetter) external {
        require(msg.sender == feeToSetter, "V2: FORBIDDEN");
        feeToSetter = _feeToSetter;
    }

    /**
     * @dev Returns the keccak256 hash of the V2Pair init code.
     * This is needed for the Router to calculate pair addresses off-chain.
     */
    function INIT_CODE_PAIR_HASH() external pure returns (bytes32) {
        return keccak256(type(V2Pair).creationCode);
    }
}
