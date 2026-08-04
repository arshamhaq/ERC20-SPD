//SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import "../src/ERC20SPD.sol";

contract DeployERC20SPD is
    Script /*treasury, admin, pauser, minter all myself*/
{
    function run() external {
        uint256 isTest = vm.envUint("TEST_MODE");
        uint256 deployerPrivateKey;
        address deployerAddress;

        if (isTest == 0) {
            deployerPrivateKey = vm.envUint("PRIVATE_KEY");
            deployerAddress = vm.envAddress("OWNER_ADDRESS");
        } else {
            deployerPrivateKey = vm.envUint("PRIVATE_KEY_ANVIL");
            deployerAddress = vm.envAddress("OWNER_ADDRESS_ANVIL");
        }

        uint256 initialSupply = vm.envUint("INITIAL_SUPPLY");
        uint256 maximumSupply = vm.envUint("MAXIMUM_SUPPLY");

        vm.startBroadcast(deployerPrivateKey);

        new ERC20SPD(
            deployerAddress,
            deployerAddress,
            deployerAddress,
            initialSupply,
            maximumSupply
        );

        vm.stopBroadcast();
    }
}
