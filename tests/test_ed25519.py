"""Security (step 7): Ed25519 update-signature crypto — RFC 8032 known-answer vectors.

Restored (pytest-style) from the upstream suite that this branch deleted with ``tests/``
(upstream commit e34611e, ``tests/test_ed25519.py``; GPL-3.0, © LucsLabs Studios). The
vectors are RFC 8032 §7.1 TEST 1–3 + SHA(abc). Known-answer vectors matter here: a
self-consistent implementation bug (wrong base point, wrong hashing) would still pass a
sign→verify round trip, and ``updater.py`` trusts ``verify()`` before installing anything
(post-v1, RF-26; the fork will use its own key per ADR-0005/RN-05).
"""
import pytest

from refrata import ed25519

VECTORS = [
    ("9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60",
     "d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a", "",
     "e5564300c360ac729086e2cc806e828a84877f1eb8e5d974d873e065224901555fb8821590a33bacc61e39701cf9b46bd25bf5f0595bbe24655141438e7a100b"),
    ("4ccd089b28ff96da9db6c346ec114e0f5b8a319f35aba624da8cf6ed4fb8a6fb",
     "3d4017c3e843895a92b70aa74d1b7ebc9c982ccf2ec4968cc0cd55f12af4660c", "72",
     "92a009a9f0d4cab8720e820b5f642540a2b27b5416503f8fb3762223ebdb69da085ac1e43e15996e458f3613d0f11d8c387b2eaeb4302aeeb00d291612bb0c00"),
    ("c5aa8df43f9f837bedb7442f31dcb7b166d38535076f094b85ce3a2e0b4458f7",
     "fc51cd8e6218a1a38da47ed00230f0580816ed13ba3303ac5deb911548908025", "af82",
     "6291d657deec24024827e69c3abe01a30ce548a284743a445e3680d7db5ac3ac18ff9b538d16f290ae67f760984dc6594a7c15e9716ed28dc027beceea1ec40a"),
    ("833fe62409237b9d62ec77587520911e9a759cec1d19755b7da901b96dca3d42",
     "ec172b93ad5e563bf4932c70e1245034c35467ef2efd4d64ebf819683467e2bf",
     "ddaf35a193617abacc417349ae20413112e6fa4e89a97ea20a9eeee64b55d39a2192992a274fc1a836ba3c23a3feebbd454d4423643ce80e2a9ac94fa54ca49f",
     "dc2a4459e7369633a52b1bf277839a00201009a3efbf3ecb69bea2186c26b58909351fc9ac90b3ecfdfbc7c66431e0303dca179c138ac17ad9bef1177331a704"),
]

_IDS = [f"vector-{i}" for i in range(1, len(VECTORS) + 1)]


def _bytes(i):
    sk, pk, msg, sig = (bytes.fromhex(x) for x in VECTORS[i])
    return sk, pk, msg, sig


@pytest.mark.parametrize("i", range(len(VECTORS)), ids=_IDS)
def test_known_answer_vectors(i):
    """RFC 8032: the public key, the signature and the verification are the RFC's."""
    sk, pk, msg, sig = _bytes(i)
    assert ed25519.public_key(sk) == pk
    assert ed25519.sign(sk, msg) == sig
    assert ed25519.verify(pk, msg, sig)


@pytest.mark.parametrize("i", range(len(VECTORS)), ids=_IDS)
def test_tampering_and_bad_keys_fail(i):
    """Anything other than the exact signed message/key/signature must not verify."""
    _sk, pk, msg, sig = _bytes(i)
    other_pk = _bytes((i + 1) % len(VECTORS))[1]
    flipped = sig[:10] + bytes([sig[10] ^ 1]) + sig[11:]
    assert not ed25519.verify(pk, msg + b"x", sig)          # other message
    assert not ed25519.verify(pk, msg, flipped)              # flipped bit in signature
    assert not ed25519.verify(other_pk, msg, sig)            # wrong public key
    assert not ed25519.verify(pk[:31], msg, sig)             # short public key
    assert not ed25519.verify(pk, msg, sig[:63])             # short signature
