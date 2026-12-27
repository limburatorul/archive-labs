Archive Labs - open, extract and make archives

Opens 7z, ZIP, RAR (RAR5 too), TAR, GZ, XZ, BZ2, ZST, ISO, CAB, WIM and more.
Creates 7z (LZMA2, the best compression), ZIP, TAR, TAR.GZ and TAR.XZ, with AES-256 passwords for 7z and ZIP.

- Double click an archive, or drop it on the window, to see what is inside. Double click a file to open it.
- Drop files or folders on the window to make an archive.
- In Explorer, right click (Windows 11: "Show more options") > Archive Labs:
  Extract here, Extract to folder, Add to archive..., Compress to .7z, Compress to .zip.
- To open archives with a double click: Settings > Apps > Default apps > Archive Labs.

Extracting never overwrites a file: when a name is taken, the extracted file gets a numbered name.

RAR archives are created only on a computer where WinRAR is installed, through its Rar.exe: the RAR format is closed,
and no other program may write it. Opening and extracting RAR needs nothing else.

Passwords: a ZIP password can only have plain ASCII characters (ZIP never defined how to store the others).
WinRAR can only take passwords whose letters are in Windows' own character set. 7z takes any password.

Built on 7-Zip (7-Zip\7z.exe and 7z.dll), Copyright (C) 1999-2026 Igor Pavlov, under the GNU LGPL with the unRAR
licence restriction: see 7-Zip\License.txt. Its source code is at https://www.7-zip.org/ (version 26.06).
