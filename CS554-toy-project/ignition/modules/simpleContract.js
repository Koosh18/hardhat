const { buildModule } = require("@nomicfoundation/hardhat-ignition/modules");

module.exports = buildModule("simpleContractModule", (m) => {

  const simpleContract = m.contract("simpleContract");

  return { simpleContract };
});

