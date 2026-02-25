// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {AccessControlManager} from "./AccessControlManager.sol";

interface ICustodyManager {
    function initCustody(uint256 evidenceId, address initialHolder) external;
}

contract EvidenceManager {
    AccessControlManager public accessControl;
    address public custodyManager;

    struct Evidence {
        uint256 caseId;
        bytes32 fileHash;
        string ipfsCID;
        address uploadedBy;
        uint256 timestamp;
        bool isActive;
    }

    mapping(uint256 => Evidence) private evidences;
    mapping(uint256 => uint256[]) private caseToEvidenceIds;
    uint256 private evidenceCounter;
    
    event EvidenceAdded(
        uint256 indexed evidenceId,
        uint256 indexed caseId,
        address uploadedBy
    );

    event EvidenceDeactivated(
        uint256 indexed evidenceId,
        address by
    );

    modifier onlyRole(bytes32 role) {
        require(accessControl.hasRole(role, msg.sender), "Unauthorized Check Role");
        _;
    }

    constructor(address _accessControlAddress) {
        accessControl = AccessControlManager(_accessControlAddress);
    }

    function setCustodyManager(address _custodyManager) external onlyRole(accessControl.DEFAULT_ADMIN_ROLE()) {
        custodyManager = _custodyManager;
    }

    function addEvidence(
        uint256 caseId,
        bytes32 fileHash,
        string memory ipfsCID
    ) external {
        require(
            accessControl.hasRole(accessControl.POLICE_ROLE(), msg.sender) ||
            accessControl.hasRole(accessControl.FORENSIC_ROLE(), msg.sender),
            "Must be police or forensic"
        );
        require(custodyManager != address(0), "CustodyManager not set");

        uint256 evidenceId = ++evidenceCounter;
        
        evidences[evidenceId] = Evidence({
            caseId: caseId,
            fileHash: fileHash,
            ipfsCID: ipfsCID,
            uploadedBy: msg.sender,
            timestamp: block.timestamp,
            isActive: true
        });

        caseToEvidenceIds[caseId].push(evidenceId);

        emit EvidenceAdded(evidenceId, caseId, msg.sender);
        ICustodyManager(custodyManager).initCustody(evidenceId, msg.sender);
    }

    function getEvidence(uint256 evidenceId) external view returns (Evidence memory) {
        return evidences[evidenceId];
    }

    function getEvidenceByCase(uint256 caseId) external view returns (uint256[] memory) {
        return caseToEvidenceIds[caseId];
    }

    function deactivateEvidence(uint256 evidenceId) external onlyRole(accessControl.JUDGE_ROLE()) {
        require(evidences[evidenceId].isActive, "Already inactive");
        evidences[evidenceId].isActive = false;
        emit EvidenceDeactivated(evidenceId, msg.sender);
    }

    function getEvidenceCounter() external view returns (uint256) {
        return evidenceCounter;
    }
}
