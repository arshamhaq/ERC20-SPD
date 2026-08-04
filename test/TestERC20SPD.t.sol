// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {ERC20SPD} from "../src/ERC20SPD.sol";

contract ERC20SPDTest is Test {
    uint256 internal constant INITIAL_SUPPLY = 1_000 ether;
    uint256 internal constant MAXIMUM_SUPPLY = 10_000 ether;

    ERC20SPD internal token;
    address internal admin;
    address internal minter;
    address internal pauser;
    address internal holder;
    address internal spender;
    address internal recipient;
    address internal attacker;
    bytes32 internal minterRole;

    function setUp() public {
        admin = makeAddr("admin");
        minter = makeAddr("minter");
        pauser = makeAddr("pauser");
        holder = makeAddr("holder");
        spender = makeAddr("spender");
        recipient = makeAddr("recipient");
        attacker = makeAddr("attacker");

        token = new ERC20SPD(
            admin,
            minter,
            pauser,
            INITIAL_SUPPLY,
            MAXIMUM_SUPPLY
        );
        minterRole = token.MINTER_ROLE();
    }

    // Constructor and initial configuration

    function testNameAndSymbolAreCorrect() public view {
        assertEq(token.name(), "Spades");
        assertEq(token.symbol(), "SPD");
    }

    function testTreasuryReceivesInitialSupply() public view {
        assertEq(token.i_treasury(), address(this));
        assertEq(token.balanceOf(token.i_treasury()), INITIAL_SUPPLY);
    }

    function testTotalSupplyIsCorrect() public view {
        assertEq(token.totalSupply(), INITIAL_SUPPLY);
    }

    function testCapIsCorrect() public view {
        assertEq(token.cap(), MAXIMUM_SUPPLY);
    }

    function testInitialRolesBelongToCorrectAccounts() public view {
        assertTrue(token.hasRole(token.DEFAULT_ADMIN_ROLE(), admin));
        assertTrue(token.hasRole(token.MINTER_ROLE(), minter));
        assertTrue(token.hasRole(token.PAUSER_ROLE(), pauser));

        assertFalse(token.hasRole(token.DEFAULT_ADMIN_ROLE(), attacker));
        assertFalse(token.hasRole(token.MINTER_ROLE(), attacker));
        assertFalse(token.hasRole(token.PAUSER_ROLE(), attacker));
    }

    function testConstructorRevertsWhenInitialSupplyExceedsCap() public {
        vm.expectRevert("Initial supply cannot be greater than maximum supply");
        new ERC20SPD(admin, minter, pauser, MAXIMUM_SUPPLY + 1, MAXIMUM_SUPPLY);
    }

    function testConstructorRevertsWhenInitialSupplyIsZero() public {
        vm.expectRevert("Initial supply cannot be 0");
        new ERC20SPD(admin, minter, pauser, 0, MAXIMUM_SUPPLY);
    }

    // ERC-20 behavior

    function testHolderCanTransfer() public {
        _fundHolder(100 ether);

        vm.prank(holder);
        assertTrue(token.transfer(recipient, 40 ether));
    }

    function testTransferUpdatesBothBalances() public {
        _fundHolder(100 ether);

        vm.prank(holder);
        token.transfer(recipient, 40 ether);

        assertEq(token.balanceOf(holder), 60 ether);
        assertEq(token.balanceOf(recipient), 40 ether);
    }

    function testHolderCanApproveSpender() public {
        _fundHolder(100 ether);

        vm.prank(holder);
        assertTrue(token.approve(spender, 25 ether));

        assertEq(token.allowance(holder, spender), 25 ether);
    }

    function testSpenderCanUseTransferFrom() public {
        _fundHolder(100 ether);
        _approveSpender(25 ether);

        vm.prank(spender);
        assertTrue(token.transferFrom(holder, recipient, 25 ether));

        assertEq(token.balanceOf(holder), 75 ether);
        assertEq(token.balanceOf(recipient), 25 ether);
    }

    function testTransferFromReducesAllowance() public {
        _fundHolder(100 ether);
        _approveSpender(25 ether);

        vm.prank(spender);
        token.transferFrom(holder, recipient, 10 ether);

        assertEq(token.allowance(holder, spender), 15 ether);
    }

    function testTransferExceedingBalanceReverts() public {
        vm.prank(holder);
        vm.expectRevert();
        token.transfer(recipient, 1);
    }

    function testTransferFromBeyondAllowanceReverts() public {
        _fundHolder(100 ether);
        _approveSpender(25 ether);

        vm.prank(spender);
        vm.expectRevert();
        token.transferFrom(holder, recipient, 26 ether);
    }

    // Minting

    function testMinterCanMint() public {
        vm.prank(minter);
        token.mint(recipient, 10 ether);

        assertEq(token.balanceOf(recipient), 10 ether);
    }

    function testNonMinterCannotMint() public {
        vm.prank(attacker);
        vm.expectRevert();
        token.mint(recipient, 10 ether);
    }

    function testMintingIncreasesSupplyAndRecipientBalance() public {
        vm.prank(minter);
        token.mint(recipient, 10 ether);

        assertEq(token.totalSupply(), INITIAL_SUPPLY + 10 ether);
        assertEq(token.balanceOf(recipient), 10 ether);
    }

    function testMintingExactlyToCapSucceeds() public {
        uint256 amountToCap = MAXIMUM_SUPPLY - INITIAL_SUPPLY;

        vm.prank(minter);
        token.mint(recipient, amountToCap);

        assertEq(token.totalSupply(), MAXIMUM_SUPPLY);
        assertEq(token.balanceOf(recipient), amountToCap);
    }

    function testMintingAboveCapReverts() public {
        vm.prank(minter);
        vm.expectRevert();
        token.mint(recipient, MAXIMUM_SUPPLY - INITIAL_SUPPLY + 1);
    }

    // Burning

    function testHolderCanBurn() public {
        _fundHolder(100 ether);

        vm.prank(holder);
        token.burn(40 ether);

        assertEq(token.balanceOf(holder), 60 ether);
    }

    function testBurningReducesBalanceAndTotalSupply() public {
        _fundHolder(100 ether);

        vm.prank(holder);
        token.burn(40 ether);

        assertEq(token.balanceOf(holder), 60 ether);
        assertEq(token.totalSupply(), INITIAL_SUPPLY - 40 ether);
    }

    function testApprovedSpenderCanCallBurnFrom() public {
        _fundHolder(100 ether);
        _approveSpender(40 ether);

        vm.prank(spender);
        token.burnFrom(holder, 40 ether);

        assertEq(token.balanceOf(holder), 60 ether);
        assertEq(token.totalSupply(), INITIAL_SUPPLY - 40 ether);
    }

    function testBurnFromReducesAllowance() public {
        _fundHolder(100 ether);
        _approveSpender(40 ether);

        vm.prank(spender);
        token.burnFrom(holder, 10 ether);

        assertEq(token.allowance(holder, spender), 30 ether);
    }

    function testUnapprovedBurningReverts() public {
        _fundHolder(100 ether);

        vm.prank(spender);
        vm.expectRevert();
        token.burnFrom(holder, 1);
    }

    // Pausing

    function testPauserCanPauseAndUnpause() public {
        vm.startPrank(pauser);
        token.pause();
        assertTrue(token.paused());

        token.unpause();
        assertFalse(token.paused());
        vm.stopPrank();
    }

    function testUnauthorizedAccountCannotPause() public {
        vm.prank(attacker);
        vm.expectRevert();
        token.pause();
    }

    function testTransfersRevertWhilePaused() public {
        _pause();

        vm.expectRevert();
        token.transfer(recipient, 1);
    }

    function testMintingRevertsWhilePaused() public {
        _pause();

        vm.prank(minter);
        vm.expectRevert();
        token.mint(recipient, 1);
    }

    function testBurningRevertsWhilePaused() public {
        _pause();

        vm.expectRevert();
        token.burn(1);
    }

    function testNormalOperationsResumeAfterUnpausing() public {
        _pause();
        vm.prank(pauser);
        token.unpause();

        assertTrue(token.transfer(recipient, 1));
        assertEq(token.balanceOf(recipient), 1);
    }

    // Role management

    function testAdminCanGrantRole() public {
        vm.prank(admin);
        assertTrue(token.GrantRole(minterRole, attacker));

        assertTrue(token.hasRole(minterRole, attacker));
    }

    function testNonAdminCannotGrantRole() public {
        vm.prank(attacker);
        vm.expectRevert();
        token.GrantRole(minterRole, attacker);
    }

    function testAdminCanRevokeRole() public {
        vm.prank(admin);
        assertTrue(token.RevokeRole(minterRole, minter));

        assertFalse(token.hasRole(minterRole, minter));
    }

    function testRevokedMinterCanNoLongerMint() public {
        vm.prank(admin);
        token.RevokeRole(minterRole, minter);

        vm.prank(minter);
        vm.expectRevert();
        token.mint(recipient, 1);
    }

    function testUserCanRenounceOwnRole() public {
        vm.prank(minter);
        token.renounceRole(minterRole, minter);

        assertFalse(token.hasRole(minterRole, minter));
    }

    function _fundHolder(uint256 amount) internal {
        token.transfer(holder, amount);
    }

    function _approveSpender(uint256 amount) internal {
        vm.prank(holder);
        token.approve(spender, amount);
    }

    function _pause() internal {
        vm.prank(pauser);
        token.pause();
    }
}
