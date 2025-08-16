// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

contract PublicHealthReports is Ownable {
    struct HealthReport {
        bytes32 dataHash;
        string reportType;
        string location;
        address submittedBy;
        uint256 timestamp;
        string ipfsHash;
        bool isActive;
    }

    mapping(bytes32 => HealthReport) public reports;
    mapping(string => bytes32[]) public reportsByLocation;
    mapping(string => bytes32[]) public reportsByType;

    event ReportSubmitted(
        bytes32 indexed reportHash,
        string indexed location,
        string reportType,
        address indexed submitter
    );
    event ReportDeactivated(bytes32 indexed reportHash);

    constructor() Ownable(msg.sender) {}

    function submitHealthReport(
        bytes32 _dataHash,
        string memory _reportType,
        string memory _location,
        string memory _ipfsHash
    ) external {
        require(reports[_dataHash].timestamp == 0, "Report already exists");

        reports[_dataHash] = HealthReport({
            dataHash: _dataHash,
            reportType: _reportType,
            location: _location,
            submittedBy: msg.sender,
            timestamp: block.timestamp,
            ipfsHash: _ipfsHash,
            isActive: true
        });

        reportsByLocation[_location].push(_dataHash);
        reportsByType[_reportType].push(_dataHash);

        emit ReportSubmitted(_dataHash, _location, _reportType, msg.sender);
    }

    function deactivateReport(bytes32 _dataHash) external onlyOwner {
        require(reports[_dataHash].timestamp != 0, "Report not found");
        reports[_dataHash].isActive = false;
        emit ReportDeactivated(_dataHash);
    }

    function verifyHealthReport(
        bytes32 _dataHash
    ) external view returns (bool exists, HealthReport memory report) {
        exists = reports[_dataHash].timestamp != 0 && reports[_dataHash].isActive;
        if (exists) {
            report = reports[_dataHash];
        }
    }

    function getReportsByLocation(
        string memory _location
    ) external view returns (bytes32[] memory) {
        return reportsByLocation[_location];
    }

    function getReportsByType(
        string memory _reportType
    ) external view returns (bytes32[] memory) {
        return reportsByType[_reportType];
    }
}
