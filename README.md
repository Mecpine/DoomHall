# Doom Hall

Homebrew D&D 5e content for [Aurora Builder](https://aurorabuilder.com/), made by Emruva for our table: subclasses, feats and spells. Every file comes in **English** and **Turkish**.

*Türkçe açıklama aşağıda.*

---

## Install in Aurora

1. Open Aurora Builder and go to **Additional Content**.
2. Paste this index URL and add it:

   ```
   https://raw.githubusercontent.com/Mecpine/DoomHall/main/DoomHall.index
   ```

3. Let Aurora download the files and restart it if it asks.

Look for the **DOOM HALL** source in Aurora's source list.

### Getting updates

Use Aurora's **check for updates** option. It downloads any file whose version has gone up.

> If you added the index before November 2026 and updates never arrived, remove the index and add it again **once**. After that, updates come through on their own.

### English or Turkish?

Both languages load together. Turkish versions end with **(TR)**, e.g. *Hellwanderer* is English and *Hellwanderer (TR)* is Turkish. Pick whichever you want to read.

---

## What's inside

### Subclasses

| Class | Subclass |
|---|---|
| Artificer | Electro Jumper, Heart of Forge |
| Barbarian | Path of the Primordials, Path of the Unyielding Colossus |
| Cleric | Lostpray, Shadow Domain |
| Druid | Circle of the Rotten Oak, Wrath of Nature |
| Fighter | Crimson Knight |
| Paladin | Oath of Opression |
| Ranger | Hellwanderer, Shadowlurker |
| Rogue | Stellar Strider |
| Sorcerer | Eternal Fire |

### Feats & fighting styles

- **Fighting styles:** Mariner, Sword and Board
- **Feats:** Great Weapon Master, Sharpshooter, Defensive Duelist, Savage Attacker (reworked versions)

### Spells

Around 90 new spells for many classes, in `Spell.xml` and `spell_2.xml`. The Shadow Domain, Lostpray, Heart of Forge and Electro Jumper subclasses grant some of them.

---

## For contributors

```
DoomHall.index          ← the file Aurora reads; lists every content file
DoomHall/
  Sources.xml           ← the "DOOM HALL" source
  Hellwanderer.xml      ← English
  Hellwanderer_TR.xml   ← Turkish copy
  ...
bump.ps1 / bump.cmd     ← version bump script (run before every push)
```

### How to push a change so Aurora picks it up

Aurora only downloads a file again when the `<update version="...">` number inside it goes up. You don't have to do that by hand:

1. Edit or add your XML files in `DoomHall/`.
2. **Double-click `bump.cmd`** (or run `.\bump.ps1`). It:
   - raises the version of every file you changed (`1.1` → `1.2`)
   - adds new files to `DoomHall.index` and raises the index version
   - warns you if a file is missing its version line or has a wrong file name in it
3. Commit and push.

It's safe to run more than once.

### Rules for new content

- Start new files from a copy of an existing one, so the `<info>` / `<update>` block is already there. Change the file name and URL inside it.
- **English and Turkish versions must have the same rules.** Only the text should differ.
- Turkish copies use the same IDs with `_TR` added at the end, and names with ` (TR)` added at the end.
- **Never change an existing ID.** Characters that use it will break.

---

## Türkçe

Aurora Builder için ev yapımı D&D 5e içerikleri: subclasslar, featler ve büyüler. Her dosyanın **İngilizce** ve **Türkçe** sürümü vardır.

**Kurulum:** Aurora'da **Additional Content** bölümüne şu adresi ekleyin:

```
https://raw.githubusercontent.com/Mecpine/DoomHall/main/DoomHall.index
```

**Güncellemeler:** Aurora'da güncellemeleri kontrol etmeniz yeterli. Index'i Kasım 2026'dan önce eklediyseniz ve güncellemeler hiç gelmediyse, index'i **bir kere** silip yeniden ekleyin. Sonrasında güncellemeler kendiliğinden gelir.

**Dil:** İki dil birlikte yüklenir. Türkçe sürümlerin adının sonunda **(TR)** yazar, örneğin *Hellwanderer (TR)*.

**Katkıda bulunanlar için:** Dosyaları düzenledikten sonra push etmeden önce `bump.cmd` dosyasına çift tıklayın. Değişen dosyaların versiyonu yükselir ve yeni dosyalar index'e eklenir. Türkçe ve İngilizce dosyalardaki kurallar aynı kalmalı, yalnızca metin farklı olmalı. Var olan ID'leri asla değiştirmeyin.
