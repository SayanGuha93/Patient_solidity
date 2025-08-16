const { expect } = require("chai");
const { ethers, deployments, network } = require("hardhat");
const { developmentChains } = require("../../helper-hardhat-config");

!developmentChains.includes(network.name)
  ? describe.skip
  : describe("PublicHealthReports - Unit Tests", function () {
      let PublicHealthReports, deployer, accounts;

      const testData = {
        hash: ethers.keccak256(ethers.toUtf8Bytes("sample data")),
        type: "outbreak",
        location: "District A",
        ipfs: "QmSampleHash123",
      };

      beforeEach(async function () {
        accounts = await ethers.getSigners();
        deployer = accounts[0]; // keep as signer, not just address

        await deployments.fixture(["pubhealth"]); // requires tag in deploy script
        const deployment = await deployments.get("PublicHealthReports");
        PublicHealthReports = await ethers.getContractAt(
          "PublicHealthReports",
          deployment.address,
          deployer
        );
      });

      describe("Contract Initialization", function () {
        it("deploys with correct initial state", async function () {
          expect(PublicHealthReports.target).to.not.equal(ethers.ZeroAddress);

          const locationReports = await PublicHealthReports.getReportsByLocation(
            testData.location
          );
          const typeReports = await PublicHealthReports.getReportsByType(
            testData.type
          );

          expect(locationReports).to.be.an("array").that.is.empty;
          expect(typeReports).to.be.an("array").that.is.empty;
        });
      });

      describe("Report Verification", function () {
        it("returns false for non-existent report", async function () {
          const fakeHash = ethers.keccak256(ethers.toUtf8Bytes("fake"));
          const [exists, report] = await PublicHealthReports.verifyHealthReport(fakeHash);

          expect(exists).to.be.false;
          expect(report.timestamp).to.equal(0);
        });

        it("handles zero hash correctly", async function () {
          const [exists, report] = await PublicHealthReports.verifyHealthReport(
            ethers.ZeroHash
          );

          expect(exists).to.be.false;
          expect(report.isActive).to.be.false;
        });
      });

      describe("Query Functions", function () {
        it("returns empty array for non-existent location", async function () {
          const reports = await PublicHealthReports.getReportsByLocation("NonExistent");
          expect(reports).to.be.an("array").that.is.empty;
        });

        it("returns empty array for non-existent type", async function () {
          const reports = await PublicHealthReports.getReportsByType("invalid_type");
          expect(reports).to.be.an("array").that.is.empty;
        });

        it("handles empty string inputs", async function () {
          const locationReports = await PublicHealthReports.getReportsByLocation("");
          const typeReports = await PublicHealthReports.getReportsByType("");

          expect(locationReports).to.be.an("array").that.is.empty;
          expect(typeReports).to.be.an("array").that.is.empty;
        });
      });

      describe("Data Structure Validation", function () {
        it("maintains proper mapping structure", async function () {
          const locationReports = await PublicHealthReports.getReportsByLocation("TestDistrict");
          const typeReports = await PublicHealthReports.getReportsByType("test_outbreak");

          expect(locationReports).to.be.an("array");
          expect(typeReports).to.be.an("array");
        });

        it("handles special characters in strings", async function () {
          const specialLocation = "District-A/B & C";
          const specialType = "outbreak_2024@rural";

          const locationReports = await PublicHealthReports.getReportsByLocation(specialLocation);
          const typeReports = await PublicHealthReports.getReportsByType(specialType);

          expect(locationReports).to.be.an("array").that.is.empty;
          expect(typeReports).to.be.an("array").that.is.empty;
        });
      });

      describe("Edge Cases", function () {
        it("handles maximum length strings", async function () {
          const longString = "A".repeat(500);

          const reports = await PublicHealthReports.getReportsByLocation(longString);
          expect(reports).to.be.an("array").that.is.empty;
        });

        it("handles duplicate hash queries consistently", async function () {
          const [exists1] = await PublicHealthReports.verifyHealthReport(testData.hash);
          const [exists2] = await PublicHealthReports.verifyHealthReport(testData.hash);

          expect(exists1).to.equal(exists2);
        });
      });
    });

