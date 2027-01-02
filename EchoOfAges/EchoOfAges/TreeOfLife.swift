// TreeOfLife.swift
// EchoOfAges
//
// Constants for the Tree of Life meta-puzzle.
//
// TIER PROGRESSION (gate-key chain):
// Each civilization produces a gate-key symbol at Level 5. That key is
// required by the next civilization to unlock its own Level 5 element.
//
//   Egypt ──► Norse    (needs Egypt's Djed 𓊽)
//   Egypt ──► Sumerian (needs Egypt's Neter 𓊹)
//   Norse ──► Maya     (needs Norse's Algiz ᛉ)
//   Sumerian ──► Celtic (needs Sumerian's AN 𒀭)
//   Maya ──► China L1 gate mark (≋ carved into Hook piece B)
//   Celtic ──► China L1 gate mark (ᚅ carved into Strip piece A)
//   China ──► Mandu Tablet mastermind
//
// MANDU TABLET MASTERMIND (7 symbols, 6 slots):
// Each civilization contributes one tree-part symbol to the mastermind.
// It is the same mark the civilization's final tablet revealed, the one recorded in
// the Field Diary. Egypt reveals two: the Djed is its own, the Neter only points to Sumer.
// A 7th symbol — the Ramer mark ᚱ — was already on the tablet when found.
// The player places 6 symbols in the correct order; ᚱ is always left over.
//
// Correct placement order (left to right):
//   BOUGH  · WATER · TRUNK · ROOTS · FROND · SOLAR
//   𒀭 AN  · ≋ Wav · 𓊽 Djd · ᛉ Alg · ᚅ Nion · ☰ Qian
//   Sumer  · Maya  · Egypt · Norse · Celtic · China

import Foundation

// MARK: - Tree of Life Keys

enum TreeOfLifeKeys {

    // MARK: The Six Keys

    /// Djed pillar hieroglyph — the axis that holds everything up. Clue for Norse Level 1.
    static let egypt        = "𓊽"

    /// Neter hieroglyph — Egyptian symbol for "the divine / god". Clue for Sumerian Level 1.
    /// Egypt's ruins contain two foreign marks: the Djed (pointing to Norse) and Neter (pointing to Sumerian).
    static let egyptNeter   = "𓊹"

    /// Algiz rune — arms reaching down like roots. Clue for Maya Level 1.
    static let norse    = "ᛉ"

    /// AN cuneiform mark — what was above before the flood, the divine anchor.
    static let sumerian = "𒀭"

    /// Three waves — the sea the tree grows from. Passed on to China.
    /// Found carved beside a Maya calendar wheel; not a Maya glyph.
    static let maya     = "≋"

    /// Nion/Ash, value 5 — the Ogham ash-tree mark found at the end of a Celtic stone.
    static let celtic   = "ᚅ"

    /// Qian trigram — three unbroken lines, heaven, the light that reveals all form.
    static let china    = "☰"

    // MARK: - Ramer Mark

    /// The seventh mastermind symbol — attached to no civilization.
    /// References: Raidho rune (road/journey), German heritage, the Ramer name, cattle farmers.
    /// It was carved on the Mandu Tablet before any of the six teaching tablets were found.
    /// In the mastermind game ᚱ is always left over — it occupies no slot; it was already there.
    static let ramerMark = "ᚱ"

    // MARK: - Tree Part Symbols

    /// Each civilization's contribution to the Mandu Tablet mastermind.
    /// These represent the civilization's named role in the Tree of Life
    /// (TRUNK · ROOTS · BOUGH · WATER · FROND · SOLAR).
    ///
    /// Always the same symbol as `produced(by:)`, so the mark in the diary is the mark on the tablet.

    static let treeTrunk = egypt  // Egypt   — Djed pillar · TRUNK
    //                              The Djed is the World Pillar, the vertical axis of all things.
    static let treeRoots = norse  // Norse   — Algiz rune · ROOTS
    //                              Arms reaching down into the earth — Yggdrasil's deep roots.
    static let treeBough = sumerian  // Sumerian — AN, the great bough reaching toward heaven · BOUGH
    static let treeWater = maya  // Maya    — triple waves · WATER
    //                              The tree grows from the primordial sea.
    static let treeFrond = celtic  // Celtic  — Nion/Ash, frond of the sacred grove · FROND
    static let treeSolar = china  // Chinese — Qian trigram, heaven and light · SOLAR

    /// Returns the tree-part symbol for a civilization.
    static func treePartSymbol(for civ: CivilizationID) -> String {
        switch civ {
        case .egyptian: return treeTrunk
        case .norse:    return treeRoots
        case .sumerian: return treeBough
        case .maya:     return treeWater
        case .celtic:   return treeFrond
        case .chinese:  return treeSolar
        }
    }

    /// All 7 mastermind symbols in display order: 6 tree parts + the Ramer mark.
    static let masterMindSymbols: [String] = [
        treeTrunk, treeRoots, treeBough, treeWater, treeFrond, treeSolar, ramerMark
    ]

    /// The correct 6-symbol left-to-right arrangement for the Mandu Tablet mastermind.
    /// Derived from `tabletOrder` — each civilization's tree-part symbol in tablet sequence.
    /// The Ramer mark is always left over and is never placed in a slot.
    static var masterMindSolution: [String] {
        tabletOrder.map { treePartSymbol(for: $0) }
    }

    // MARK: Mandu Tablet

    /// Correct left-to-right placement order.
    /// BOUGH → WATER → TRUNK → ROOTS → FROND → SOLAR
    static let tabletOrder: [CivilizationID] = [
        .sumerian,  // BOUGH — the great branch; oldest carved stone above the flood
        .maya,      // WATER — the tree grows from the primordial sea
        .egyptian,  // TRUNK — the World Pillar, the axis connecting all
        .norse,     // ROOTS — Yggdrasil's deep roots threading all nine worlds
        .celtic,    // FROND — each Ogham letter a leaf, each leaf a word
        .chinese    // SOLAR — the form only visible in the light above
    ]

    // MARK: Key Lookup

    /// The key symbol produced by a civilization on Level 5 completion.
    static func produced(by civ: CivilizationID) -> String? {
        switch civ {
        case .egyptian: return egypt
        case .norse:    return norse
        case .sumerian: return sumerian
        case .maya:     return maya
        case .celtic:   return celtic
        case .chinese:  return china
        }
    }

    /// The single key symbol required by a civilization to unlock its Level 5 element.
    /// Returns nil for Egypt (no key required) and China (two keys — use chinaRequiredKeys).
    static func required(by civ: CivilizationID) -> String? {
        switch civ {
        case .egyptian: return nil           // first — no key required
        case .norse:    return egypt         // needs Egypt's Djed pillar 𓊽
        case .sumerian: return egyptNeter    // needs Egypt's Neter mark 𓊹 (the divine)
        case .maya:     return norse     // needs Norse's Algiz rune
        case .celtic:   return sumerian  // needs Sumerian's AN mark
        case .chinese:  return nil       // two keys — see chinaRequiredKeys
        }
    }

    /// The two gate marks embedded in China's Level 1 wooden blocks.
    /// ≋ (Maya) on Hook B, ᚅ (Celtic) on Strip A — appear adjacent when solved.
    static let chinaRequiredKeys: [String] = [maya, celtic]   // [≋, ᚅ]

    // MARK: Choice Picker

    /// Six choices shown when a civilization's Level 5 missing element is tapped.
    /// The correct key is included; the rest are plausible decoys from the same writing system.
    static func choices(for civ: CivilizationID) -> [String] {
        switch civ {
        case .norse:    return ["𓊽", "𓅱", "𓆑", "𓇳", "𓈖", "𓊪"]   // Egyptian hieroglyphs
        case .sumerian: return ["𓊽", "𓏏", "𓂀", "𓇌", "𓊹", "𓃭"]   // Egyptian hieroglyphs
        case .maya:     return ["ᛉ", "ᚠ", "ᚢ", "ᛟ", "ᛏ", "ᚾ"]      // Norse runes
        case .celtic:   return ["𒀭", "𒀯", "𒆷", "𒄑", "𒐈", "𒀰"]   // Sumerian cuneiform
        case .chinese:  return []   // two pickers — see chinaSlot1Choices / chinaSlot2Choices
        case .egyptian: return []   // no key required
        }
    }

    // China's gate marks are physically embedded in the Level 1 wooden blocks
    // (≋ on Hook B, ᚅ on Strip A). No cycling picker is shown — solving the
    // puzzle reveals the marks side by side. These arrays kept for reference only.
    static let chinaGateMarks: [String] = [maya, celtic]   // [≋, ᚅ]

    // MARK: - Order Clue

    /// The line around the rim of the Mandu Tablet. Names the six tree parts in `tabletOrder`.
    /// Shown in the Field Diary once all six marks are known.
    static let rimInscription = "The bough reaches highest. The water climbs to meet it. The trunk stands between them. The roots drink in the dark. The frond unfolds. The sun reveals it all."

    // MARK: - Acrostic Letters

    /// The acrostic letter for a civilization's puzzle level, spelling out its Tree of Life role.
    /// Egypt=TRUNK, Norse=ROOTS, Sumerian=BOUGH, Maya=WATER, Celtic=FROND, Chinese=SOLAR
    /// levelIndex is 0-based (0 = Level 1).
    static func acrosticLetter(for civ: CivilizationID, levelIndex: Int) -> Character {
        let word: String
        switch civ {
        case .egyptian: word = "TRUNK"
        case .norse:    word = "ROOTS"
        case .sumerian: word = "BOUGH"
        case .maya:     word = "WATER"
        case .celtic:   word = "FROND"
        case .chinese:  word = "SOLAR"
        }
        guard levelIndex >= 0, levelIndex < word.count else { return "?" }
        return word[word.index(word.startIndex, offsetBy: levelIndex)]
    }

    // MARK: - Key Discovery Diary Entries

    /// Title of the field-diary entry written when a civilization's Level 5 is completed.
    static func keyDiscoveryTitle(for civ: CivilizationID) -> String {
        switch civ {
        case .egyptian: return "The Djed Mark"
        case .norse:    return "The Root Rune"
        case .sumerian: return "The Heaven Mark"
        case .maya:     return "The Water Mark"
        case .celtic:   return "The Ash Mark"
        case .chinese:  return "The Heaven Trigram"
        }
    }

    /// Diary entry body text — Dr. Mandu's field note about the mysterious symbol found at Level 5.
    static func keyDiscoveryBody(for civ: CivilizationID) -> String {
        switch civ {
        case .egyptian:
            return """
            Beyond the final seal, among the hieroglyphs I had spent weeks learning, two marks stood apart. Neither belonged to our five-symbol set. Both carved deeper — more deliberate. Left by someone who knew what they were doing.

            The first: a vertical column with horizontal bands and a flat base. The Djed pillar. Spine of Osiris. It stands the way a trunk stands — what endures when everything else falls away. I believe this is Egypt's own mark, the one meant for the empty space.

            The second, a few hand-widths to the right: the Neter. Egypt's mark for the divine itself — the sign placed before the name of any god. It stood alone, unattached to any word.

            Two marks. Two messages. Both addressed, I believe, to whoever came next. I do not yet know where they point. But I have copied them carefully, and I expect to be asked for both.
            """
        case .norse:
            return """
            The final runestone solved. The last path closed. And there, in a corner that should have been blank, a rune carved in a different hand.

            It was not part of the path. This was Algiz: one stem, arms spread wide. Turn the stone over and the arms reach down into the earth like roots. The north had a name for roots like that. Yggdrasil, the ash tree whose roots thread nine worlds.

            Someone set it apart so that it would be noticed. I copied it carefully. I do not yet know where it points.
            """
        case .sumerian:
            return """
            I was nearly finished transcribing when I found it. Tucked in the margin, isolated from the inscription — the AN mark. The divine determinative, placed before the names of gods in the oldest writing on earth.

            Here it stands alone. Not part of any sentence. Its points spread outward like the highest bough of a tree, reaching for whatever is above it.

            A door, perhaps, with something I cannot yet see behind it. I noted it carefully. I will remember it.
            """
        case .maya:
            return """
            The Calendar Round solved — three wheels turning together. And beside the Long Wheel's final position, a mark I had never seen in any Maya codex. Not a Maya glyph at all.

            Three waves, one above another. Water. The Maya said the World Tree rose out of a sea that was there before anything else. Here is the sea.

            Someone placed it deliberately. Someone knew what they were leaving behind. I do not know yet what it means to find it here.
            """
        case .celtic:
            return """
            The final Ogham stone solved. The complete sequence. And one mark left over — one I had not accounted for. It was Nion, the ash-tree mark, but placed separately, after the inscription ends. As if to say: take this with you.

            I copied it. And then I stopped.

            An ash. I turned back to my Norse pages. Yggdrasil, whose roots thread nine worlds, is an ash tree. The Norse carver left me its roots. The Druid has left me a leaf.

            The same tree? Carved by people who never met? That is impossible. And yet here it is.
            """
        case .chinese:
            return """
            The master's tray solved. The inscription read. And in the very last character, separately carved into the lacquer finish, a trigram I did not expect. Three unbroken lines. Qian. Heaven, and the light that comes from it. The sun above the tree.

            Not an oracle bone character. Not from this tradition at all. Someone added it knowing it would be found.

            Six marks. Six tablets. One island, and no trade route that connects the peoples who carved them. I lay the marks side by side in my notes and cannot explain what I am looking at.

            But I think I am beginning to.
            """
        }
    }
}
