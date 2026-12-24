# ouch

> Fork of [dariogriffo/ouch-debian](https://github.com/dariogriffo/ouch-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

**Painless compression and decompression in the terminal.**

`ouch` stands for **Obvious Unified Compression Helper**. It picks the
format from the file extension, so the same three commands handle every
format:

```sh
ouch decompress a.zip b.tar.gz c.7z      # or: ouch d ...
ouch decompress photos.zip --dir pictures
ouch compress one.txt two.txt archive.zip # or: ouch c ...
ouch compress file.txt file.txt.lz4.zst   # chained formats
ouch list archive.tar.gz --tree           # or: ouch l ...
```

Supported formats: tar, zip, 7z, gz, xz, lzma, lzip, bz/bz2, bz3, lz4,
sz (Snappy), zst, br, and rar (decompress and list only). Every codec is
built in; no external compressor is needed.

Man pages: `man ouch`, `man ouch-compress`, `man ouch-decompress`,
`man ouch-list`. Completions for bash, fish and zsh are installed.

RAR support comes from RARLAB's UnRAR code, which is under the UnRAR
licence rather than MIT (see /usr/share/doc/ouch/copyright).

**[Upstream project](https://github.com/ouch-org/ouch)**
