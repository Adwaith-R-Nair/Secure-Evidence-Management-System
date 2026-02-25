// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {AccessControlManager} from "../src/AccessControlManager.sol";

contract AccessControlManagerTest is Test {
    AccessControlManager public accessControl;
    address public admin = address(1);
    address public police = address(2);

    function setUp() public {
        vm.startPrank(admin);
        accessControl = new AccessControlManager();
        vm.stopPrank();
    }

    function test_AdminRoleAssigned() public view {
        assertTrue(accessControl.hasRole(accessControl.DEFAULT_ADMIN_ROLE(), admin));
    }

    function test_AdminCanGrantRole() public {
        bytes32 role = accessControl.POLICE_ROLE();
        vm.prank(admin);
        accessControl.grantRole(role, police);
        assertTrue(accessControl.hasRole(role, police));
    }

    function test_NonAdminCannotGrantRole() public {
        bytes32 role = accessControl.POLICE_ROLE();
        vm.prank(police);
        vm.expectRevert();
        accessControl.grantRole(role, police);
    }
}
