# Publishing Refrata on the Microsoft Store

Through the Store, Microsoft itself signs the package. People who install from there do not see the
SmartScreen alert, and you do not need to buy a certificate.

## 1. Account and name (once)

1. Create the developer account at <https://storedeveloper.microsoft.com>. Individual accounts are
   free. Company accounts (in LucsLabs Studios' name) go through company verification.
2. In Partner Center, under **Apps and games › New product › MSIX or PWA app**, reserve the name
   **Refrata**. If the name is free, the reservation already guarantees that nobody else publishes
   with it on the Store.
3. Open **Product management › Product identity** and copy the three values into
   `packaging/windows/msix/store.json`, following the model of
   `packaging/windows/msix/store.example.json`:

   | Partner Center | store.json |
   |---|---|
   | Package/Identity/Name | `name` |
   | Package/Identity/Publisher (`CN=…`) | `publisher` |
   | Package/Properties/PublisherDisplayName | `publisherDisplayName` |

## 2. Generate the package

```powershell
python tools/build.py           # also produces dist\Refrata-1.0.0.0-x64-store.msix
```

The Store package ships **unsigned**, because Microsoft signs it at publication. For each new
version, bump `__version__` in `src/refrata/__init__.py`. The Store requires the last version number
to be 0, and the build already takes care of that.

## 3. Submission

| Section | What to fill |
|---|---|
| Pricing and availability | Free; markets of your choice |
| Properties | Category **Multimedia** (or Music & video); tick "accesses the internet" (streams) |
| Age rating | Quick questionnaire: the app has no own content |
| Packages | Submit `Refrata-1.0.0.0-x64-store.msix` |
| Listing (pt-BR) | Description, at least one screenshot 1366×768 or larger, keywords |
| Restricted capability `runFullTrust` | Justification: "Win32 desktop application (PySide6/Qt) packaged in MSIX; needs full trust to play media with libVLC." |

Certification usually takes from a few hours to three business days.

## 4. Review attention points

- **VLC brand:** in the listing, describe the app as "based on libVLC (VideoLAN)". Do not use "VLC"
  as name, icon or main keyword.
- **Licenses:** the package carries libVLC and the VLC modules (LGPL/GPL) and Qt (LGPL), unmodified.
  License texts go in the `LICENSES` folder. In the listing or on the site, state where the source
  code is (<https://code.videolan.org/videolan/vlc>, version 3.0.x).
- **Privacy policy:** the Store asks for a URL when the app accesses the internet. A simple page
  saying that Refrata collects no data is enough.

## Test the package on this PC

The test package (`-dev.msix`) is signed with the development certificate:

```powershell
python tests/test_msix.py --trust     # UAC: trusts the certificate and runs the Store Certification Kit
python tests/test_msix.py             # installs, runs the 44 tests inside the package, opens a file, uninstalls
python tests/test_msix.py --untrust   # UAC: removes trust
```

Windows does not accept unsigned packages containing executables (error 0x80073D2B), which is why
the test package is signed.