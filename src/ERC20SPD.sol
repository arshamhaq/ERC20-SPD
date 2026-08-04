// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Burnable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import {ERC20Capped} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Capped.sol";
import {ERC20Pausable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Pausable.sol";

contract ERC20SPD is
    ERC20,
    ERC20Burnable,
    ERC20Capped,
    ERC20Pausable,
    AccessControl
{
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");
    address public immutable i_treasury;

    constructor(
        address admin,
        address minter,
        address pauser,
        uint256 initialSupply,
        uint256 maximumSupply
    ) ERC20("Spades", "SPD") ERC20Capped(maximumSupply) {
        if (initialSupply > maximumSupply) {
            revert("Initial supply cannot be greater than maximum supply");
        }
        if (initialSupply == 0 || maximumSupply == 0) {
            revert("Initial supply cannot be 0");
        }
        //checking role addresses are nonzero
        if (
            admin == address(0) || minter == address(0) || pauser == address(0)
        ) {
            revert("Role addresses cannot be 0");
        }
        i_treasury = msg.sender;
        _mint(i_treasury, initialSupply);
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _grantRole(MINTER_ROLE, minter);
        _grantRole(PAUSER_ROLE, pauser);
    }

    function mint(address to, uint256 amount) public onlyRole(MINTER_ROLE) {
        _mint(to, amount);
    }

    //burn already exists in ERC20burnable
    //burnFrom already in ERC20Burnable

    function pause() public onlyRole(PAUSER_ROLE) {
        _pause();
    }

    function unpause() public onlyRole(PAUSER_ROLE) {
        _unpause();
    }

    function GrantRole(
        bytes32 role,
        address account
    ) public onlyRole(DEFAULT_ADMIN_ROLE) returns (bool) {
        return _grantRole(role, account);
    }

    function RevokeRole(
        bytes32 role,
        address account
    ) public onlyRole(DEFAULT_ADMIN_ROLE) returns (bool) {
        return _revokeRole(role, account);
    }

    //renounce role already exists in AccessControl

    function _update(
        address sender,
        address receiver,
        uint256 amount
    ) internal override(ERC20, ERC20Pausable, ERC20Capped) {
        //these will chec for maximum supply , and paused or not themselves.
        super._update(sender, receiver, amount);
    }

    receive() external payable {
        revert("No external currencies");
    }

    fallback() external payable {
        revert("No external currencies");
    }
}
