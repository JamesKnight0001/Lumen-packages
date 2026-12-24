# tiktoken

Pure Lumen BPE tokenizer ported from [openai/tiktoken](https://github.com/openai/tiktoken) `0.9.0` (MIT, commit `e35ab0915e37b919946b70947f1d0854196cb72c`).

## Install

```sh
lumen add tiktoken
```

## Example

```lumen
import bytes
import tiktoken

fn build_demo_bpe() -> str:
    let alpha = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    let s = ""
    for b in 0..256:
        let c0 = alpha[(b >> 2) & 63]
        let c1 = alpha[(b & 3) << 4]
        s = s + c0 + c1 + "== " + str(b) + "\n"
    s = s + "aGVsbG8= 256\n"
    s = s + "d29ybGQ= 257\n"
    s = s + "THVtZW4= 258\n"
    return s

fn main():
    let ranks = tiktoken.load_tiktoken_bpe(build_demo_bpe())
    let enc = tiktoken.new_encoding("demo", ranks, {"<|endoftext|>": 50256}, "raw")
    let toks = tiktoken.encode(enc, "hello world Lumen<|endoftext|>", ["<|endoftext|>"])
    print(f"tokens={toks}")
    print(f"decoded={tiktoken.decode(enc, toks)}")
```

## Supported features

- Exact `byte_pair_encode` / `_byte_pair_merge` algorithm matching `openai/tiktoken` `src/lib.rs`.
- `load_tiktoken_bpe(text)` parsing base64 token + integer rank `.tiktoken` vocab files (strict RFC 4648 base64, rejects duplicate token bytes, duplicate rank IDs, malformed lines).
- `new_encoding(name, mergeable_ranks, special_tokens, pat_kind)` with `"raw"`, `"r50k_base"`, `"cl100k_base"`, and `"o200k_base"` pre-tokenization splitting modes (contractions, letters, digit chunks, whitespace, punctuation).
- `encode_ordinary`, `encode` (with `allowed_special` and disallowed special token error enforcement), `decode_bytes`, `decode`, and `count_tokens`.
- Hostile input guards: rejects malformed/duplicate BPE rank entries, unknown token IDs on decode, disallowed special tokens, and inputs exceeding `1 MiB`.

## Not supported

- Downloading `.tiktoken` rank files over HTTPS (`blobfile`/`requests` cache loader).
- Bundled full 100k/200k OpenAI vocabularies (`cl100k_base.tiktoken`, `o200k_base.tiktoken`) — load any `.tiktoken` text via `load_tiktoken_bpe`.
- Full Unicode `\p{L}` / `\p{N}` regex categories in pre-tokenization (uses ASCII letter/digit/space classes + non-ASCII bytes grouped as letters).
- Multi-threaded `encode_batch` / `decode_batch` and `encode_with_unstable`.

## Verification & upstream ground truth

Token IDs (`[303, 32, 307, 33, 308, 32, 113, 117, 294, 107, 32, 98, 293, 119, 110, 32, 102, 111, 120, 32, 259, 32, 320]`), round-trip decoding, special token handling, and 20× repeated benchmark token total (`9,600`) matched a direct Python reference implementation of `openai/tiktoken` `0.9.0` `src/lib.rs` `_byte_pair_merge` (`e35ab0915e37b919946b70947f1d0854196cb72c`). (Note: Python `tiktoken` wheel was not installed in this environment, so verification used the exact algorithm ported from `src/lib.rs`.)

## Performance

Encoding 20× repeated `"hello world! the quick brown fox in Lumen "` (`total_toks=9,600`, `321`-entry mini `.tiktoken` vocab), repeated 20 times:

| Implementation | Time (20 runs) | Relative |
| --- | --- | --- |
| Python reference (`_byte_pair_merge` from `src/lib.rs`) | 600.069 ms | 1.00x |
| Lumen `tiktoken` (native LLVM, 0.90.0) | 723 ms | 1.20x slower |
| Lumen `tiktoken` (bytecode VM, 0.90.0) | 2662 ms | 4.44x slower |
