"""Functions to hash data.
"""

import base64
import hashlib


def sha256_digest(
    text: str,
    text_encoding: str = "UTF-8",
    as_base64: bool = True
) -> bytes | str:
    """Compute a SHA-256 digest for a text string.

    Parameters
    ----------
    text
        Text string for which to compute the digest.
    text_encoding
        Encoding of the text string `text`.
    as_base64
        Encode the resulting digest with URL-safe Base64? Base64 is a
        space-efficient plain text (ASCII) encoding for arbitrary bytes.

    Returns
    -------
    bytes or str
        The SHA-256 digest, as bytes or as a Base64 string (if
        `as_base64 = True`).
    """
    digest = hashlib.sha256(text.encode(text_encoding)).digest()
    if as_base64:
        digest = base64.urlsafe_b64encode(digest).decode("ascii")
    return digest
