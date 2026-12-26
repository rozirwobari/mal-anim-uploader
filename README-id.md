# Mass Animation Uploader

Plugin Roblox Studio untuk mengupload banyak animasi (`CurveAnimation` / `KeyframeSequence`) sekaligus ke akun personal atau ke group/community, lalu menyimpan hasilnya sebagai `ModuleScript` berisi daftar `assetid`.

---

## Fitur

- Upload massal animasi yang sedang di-select di Studio.
- Pilih tujuan upload:
  - **Personal account** (akun Roblox kamu)
  - **Group / Community** (jika kamu anggota group tersebut)
- Deteksi otomatis UserId Studio untuk memuat daftar community yang diikuti.
- Menampilkan jumlah animasi yang ter-select (objek non-animasi diabaikan).
- Log proses upload per animasi (berhasil/gagal) dengan warna.
- Delay 0.5 detik antar upload untuk menghindari rate limit.
- Otomatis membuat `ModuleScript` di `ServerScriptService` dengan nama `UploadedAnimations_YYYYMMDD_HHMMSS` berisi tabel `{ name, assetid }`.
- Nama animasi disanitasi (karakter kontrol dan spasi berlebih dibersihkan).
- String di-escape dengan benar saat ditulis ke Luau.

---

## Cara Pakai

1. Buka **Roblox Studio** dan buka place/project kamu.
2. Install plugin (letakkan script ini sebagai plugin, misal di folder `Plugins` sebagai `.lua` atau lewat `Plugins > Manage Plugins`).
3. Buka panel plugin **Mass Animation Uploader**.
4. Select satu atau lebih objek `CurveAnimation` / `KeyframeSequence` di Explorer.
5. Pilih tujuan upload dari dropdown:
   - `👤 Personal account`
   - `🏢 Nama Group (ID: xxxx)`
6. Klik tombol **Upload Selected**.
7. Tunggu proses selesai. Hasil upload akan:
   - Ditampilkan di log panel.
   - Disimpan otomatis sebagai `ModuleScript` di `ServerScriptService` dengan format:

```lua
return {
	{
		name = "NamaAnimasi",
		assetid = "rbxassetid://1234567890"
	},
	-- ...
}
```

---

## Struktur Script

| Bagian | Fungsi |
|---|---|
| `sanitizeName` | Membersihkan nama animasi dari karakter kontrol/spasi berlebih. |
| `escapeLuauString` | Escape string agar aman ditulis ke source Luau. |
| `getStudioUserId` | Mendapatkan UserId user yang login di Studio (fallback via `StudioService`). |
| `uploadOne` | Upload satu animasi via `AssetService:CreateAssetAsync`. |
| `UI.new` | Membangun seluruh UI panel plugin. |
| `loadGroups` | Memuat daftar group/community user secara async. |
| `rebuildDropdown` | Mengisi ulang dropdown dengan Personal + daftar group. |
| `updateSelectionInfo` | Update label jumlah animasi ter-select. |
| `logMsg` | Menambah baris log ke panel. |
| Upload handler | Proses upload massal + generate `ModuleScript`. |

---

## API yang Digunakan

- `AssetService:CreateAssetAsync(anim, Enum.AssetType.Animation, params)`
- `GroupService:GetGroupsAsync(userId)`
- `Selection:Get()` dan `Selection.SelectionChanged`
- `StudioService:GetUserId()` (fallback)

---

## Catatan Penting

- **Rate limit**: Script memberi jeda `0.5` detik antar upload. Jangan kurangi terlalu agresif.
- **Izin group**: Kamu harus punya role yang bisa upload asset di group tersebut, jika tidak upload akan gagal.
- **Tidak bisa detect UserId**: Jika Studio tidak bisa mendapatkan UserId, hanya opsi **Personal account** yang tersedia.
- **Objek non-animasi**: Objek selain `CurveAnimation` / `KeyframeSequence` akan diabaikan dan ditampilkan di label seleksi.
- **ModuleScript output**: Disimpan di `ServerScriptService` dengan nama timestamp agar tidak menimpa hasil sebelumnya.