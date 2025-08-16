// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

// Contract 1: Private Patient Records (Limited Access)
contract PatientRecords is Ownable {
    struct PatientRecord {
        bytes32 dataHash;
        address doctor; // Who treated the patient
        uint256 timestamp;
        bool isActive;
        // NO patient identifying info on blockchain
    }

    // patientId => ordered list of data hashes (append-only)
    mapping(bytes32 => bytes32[]) private _recordsOfPatient;
    mapping(bytes32 => PatientRecord) private records;
    mapping(address => bool) public authorizedDoctors;

    event RecordStored(bytes32 indexed recordHash, address indexed doctor);
    event DoctorAuthorized(address indexed doctor, bool authorized);

    modifier onlyAuthorizedDoctor() {
        require(authorizedDoctors[msg.sender], "Not authorized doctor");
        _;
    }
    constructor() Ownable(msg.sender) {}

    // Owner can authorize or deauthorize doctors
    function setDoctor(address doctor, bool authorized) external onlyOwner {
        authorizedDoctors[doctor] = authorized;
        emit DoctorAuthorized(doctor, authorized);
    }

    // Store patient record (doctor-only)
    function storePatientRecord(
        bytes32 _dataHash,
        bytes32 patientId
    ) external onlyAuthorizedDoctor {
        require(records[_dataHash].timestamp == 0, "Duplicate record");

        _recordsOfPatient[patientId].push(_dataHash);
        records[_dataHash] = PatientRecord({
            dataHash: _dataHash,
            doctor: msg.sender,
            timestamp: block.timestamp,
            isActive: true
        });
        emit RecordStored(_dataHash, msg.sender);
    }

    // Get all patient records by patientId
    function getAllPatientRecords(
        bytes32 patientId
    ) external view returns (PatientRecord[] memory) {
        bytes32[] memory hashes = _recordsOfPatient[patientId];
        PatientRecord[] memory allRecords = new PatientRecord[](hashes.length);

        for (uint256 i = 0; i < hashes.length; i++) {
            allRecords[i] = records[hashes[i]];
        }

        return allRecords;
    }
}

