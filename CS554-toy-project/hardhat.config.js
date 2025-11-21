require("@nomicfoundation/hardhat-toolbox");

module.exports = {
  solidity: "0.8.28",
  networks: {
    iitbhilaiBlockchain: {
      url: "http://10.10.0.60:8550",
      chainId: 491002,
      accounts: ["c06d7de5f9dc0de2a363df9de8b8b29b2a44f74510c2f4e1556c5b9fe905aa29"]
    }
  }
};
