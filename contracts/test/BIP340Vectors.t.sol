// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import {BIP340} from "../src/BIP340.sol";

// Official BIP-340 test vectors (bitcoin/bips bip-0340/test-vectors.csv), 32-byte-message set
// (#0-14) — the canonical correctness oracle incl. the invalid cases (pubkey-not-on-curve,
// odd-Y R, negated msg/s, infinite sG-eP, rx>=p, s>=n, pubkey x>=p). Our message is always a
// 32-byte event id, so the variable-length vectors (#15-18) are out of scope by construction.
contract BIP340VectorsTest is Test {
    function _v(bytes32 px, bytes32 rx, bytes32 s, bytes32 m) internal view returns (bool) {
        return BIP340.verify(px, rx, s, m);
    }

    function test_vector_0() public view {
        // 
        assertTrue(_v(0xf9308a019258c31049344f85f89d5229b531c845836f99b08601f113bce036f9, 0xe907831f80848d1069a5371b402410364bdf1c5f8307b0084c55f1ce2dca8215, 0x25f66a4a85ea8b71e482a74f382d2ce5ebeee8fdb2172f477df4900d310536c0, 0x0000000000000000000000000000000000000000000000000000000000000000));
    }
    function test_vector_1() public view {
        // 
        assertTrue(_v(0xdff1d77f2a671c5f36183726db2341be58feae1da2deced843240f7b502ba659, 0x6896bd60eeae296db48a229ff71dfe071bde413e6d43f917dc8dcf8c78de3341, 0x8906d11ac976abccb20b091292bff4ea897efcb639ea871cfa95f6de339e4b0a, 0x243f6a8885a308d313198a2e03707344a4093822299f31d0082efa98ec4e6c89));
    }
    function test_vector_2() public view {
        // 
        assertTrue(_v(0xdd308afec5777e13121fa72b9cc1b7cc0139715309b086c960e18fd969774eb8, 0x5831aaeed7b44bb74e5eab94ba9d4294c49bcf2a60728d8b4c200f50dd313c1b, 0xab745879a5ad954a72c45a91c3a51d3c7adea98d82f8481e0e1e03674a6f3fb7, 0x7e2d58d8b3bcdf1abadec7829054f90dda9805aab56c77333024b9d0a508b75c));
    }
    function test_vector_3() public view {
        // test fails if msg is reduced modulo p or n
        assertTrue(_v(0x25d1dff95105f5253c4022f628a996ad3a0d95fbf21d468a1b33f8c160d8f517, 0x7eb0509757e246f19449885651611cb965ecc1a187dd51b64fda1edc9637d5ec, 0x97582b9cb13db3933705b32ba982af5af25fd78881ebb32771fc5922efc66ea3, 0xffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff));
    }
    function test_vector_4() public view {
        // 
        assertTrue(_v(0xd69c3509bb99e412e68b0fe8544e72837dfa30746d8be2aa65975f29d22dc7b9, 0x00000000000000000000003b78ce563f89a0ed9414f5aa28ad0d96d6795f9c63, 0x76afb1548af603b3eb45c9f8207dee1060cb71c04e80f593060b07d28308d7f4, 0x4df3c3f68fcc83b27e9d42c90431a72499f17875c81a599b566c9889b9696703));
    }
    function test_vector_5() public view {
        // public key not on the curve
        assertFalse(_v(0xeefdea4cdb677750a420fee807eacf21eb9898ae79b9768766e4faa04a2d4a34, 0x6cff5c3ba86c69ea4b7376f31a9bcb4f74c1976089b2d9963da2e5543e177769, 0x69e89b4c5564d00349106b8497785dd7d1d713a8ae82b32fa79d5f7fc407d39b, 0x243f6a8885a308d313198a2e03707344a4093822299f31d0082efa98ec4e6c89));
    }
    function test_vector_6() public view {
        // has_even_y(R) is false
        assertFalse(_v(0xdff1d77f2a671c5f36183726db2341be58feae1da2deced843240f7b502ba659, 0xfff97bd5755eeea420453a14355235d382f6472f8568a18b2f057a1460297556, 0x3cc27944640ac607cd107ae10923d9ef7a73c643e166be5ebeafa34b1ac553e2, 0x243f6a8885a308d313198a2e03707344a4093822299f31d0082efa98ec4e6c89));
    }
    function test_vector_7() public view {
        // negated message
        assertFalse(_v(0xdff1d77f2a671c5f36183726db2341be58feae1da2deced843240f7b502ba659, 0x1fa62e331edbc21c394792d2ab1100a7b432b013df3f6ff4f99fcb33e0e1515f, 0x28890b3edb6e7189b630448b515ce4f8622a954cfe545735aaea5134fccdb2bd, 0x243f6a8885a308d313198a2e03707344a4093822299f31d0082efa98ec4e6c89));
    }
    function test_vector_8() public view {
        // negated s value
        assertFalse(_v(0xdff1d77f2a671c5f36183726db2341be58feae1da2deced843240f7b502ba659, 0x6cff5c3ba86c69ea4b7376f31a9bcb4f74c1976089b2d9963da2e5543e177769, 0x961764b3aa9b2ffcb6ef947b6887a226e8d7c93e00c5ed0c1834ff0d0c2e6da6, 0x243f6a8885a308d313198a2e03707344a4093822299f31d0082efa98ec4e6c89));
    }
    function test_vector_9() public view {
        // sG - eP is infinite. Test fails in single verification if ha
        assertFalse(_v(0xdff1d77f2a671c5f36183726db2341be58feae1da2deced843240f7b502ba659, 0x0000000000000000000000000000000000000000000000000000000000000000, 0x123dda8328af9c23a94c1feecfd123ba4fb73476f0d594dcb65c6425bd186051, 0x243f6a8885a308d313198a2e03707344a4093822299f31d0082efa98ec4e6c89));
    }
    function test_vector_10() public view {
        // sG - eP is infinite. Test fails in single verification if ha
        assertFalse(_v(0xdff1d77f2a671c5f36183726db2341be58feae1da2deced843240f7b502ba659, 0x0000000000000000000000000000000000000000000000000000000000000001, 0x7615fbaf5ae28864013c099742deadb4dba87f11ac6754f93780d5a1837cf197, 0x243f6a8885a308d313198a2e03707344a4093822299f31d0082efa98ec4e6c89));
    }
    function test_vector_11() public view {
        // sig[0:32] is not an X coordinate on the curve
        assertFalse(_v(0xdff1d77f2a671c5f36183726db2341be58feae1da2deced843240f7b502ba659, 0x4a298dacae57395a15d0795ddbfd1dcb564da82b0f269bc70a74f8220429ba1d, 0x69e89b4c5564d00349106b8497785dd7d1d713a8ae82b32fa79d5f7fc407d39b, 0x243f6a8885a308d313198a2e03707344a4093822299f31d0082efa98ec4e6c89));
    }
    function test_vector_12() public view {
        // sig[0:32] is equal to field size
        assertFalse(_v(0xdff1d77f2a671c5f36183726db2341be58feae1da2deced843240f7b502ba659, 0xfffffffffffffffffffffffffffffffffffffffffffffffffffffffefffffc2f, 0x69e89b4c5564d00349106b8497785dd7d1d713a8ae82b32fa79d5f7fc407d39b, 0x243f6a8885a308d313198a2e03707344a4093822299f31d0082efa98ec4e6c89));
    }
    function test_vector_13() public view {
        // sig[32:64] is equal to curve order
        assertFalse(_v(0xdff1d77f2a671c5f36183726db2341be58feae1da2deced843240f7b502ba659, 0x6cff5c3ba86c69ea4b7376f31a9bcb4f74c1976089b2d9963da2e5543e177769, 0xfffffffffffffffffffffffffffffffebaaedce6af48a03bbfd25e8cd0364141, 0x243f6a8885a308d313198a2e03707344a4093822299f31d0082efa98ec4e6c89));
    }
    function test_vector_14() public view {
        // public key is not a valid X coordinate because it exceeds th
        assertFalse(_v(0xfffffffffffffffffffffffffffffffffffffffffffffffffffffffefffffc30, 0x6cff5c3ba86c69ea4b7376f31a9bcb4f74c1976089b2d9963da2e5543e177769, 0x69e89b4c5564d00349106b8497785dd7d1d713a8ae82b32fa79d5f7fc407d39b, 0x243f6a8885a308d313198a2e03707344a4093822299f31d0082efa98ec4e6c89));
    }
}
