/**
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */

package xmlstream

/**
 * @see https://www.w3.org/TR/xml/#NT-NameStartChar
 */

let NameStartCharUnicodeRange = [
    ('\u{C0}', '\u{D6}'),
    ('\u{D8}', '\u{F6}'),
    ('\u{F8}', '\u{2FF}'),
    ('\u{370}', '\u{37D}'),
    ('\u{37F}', '\u{1FFF}'),
    ('\u{200C}', '\u{200D}'),
    ('\u{2070}', '\u{218F}'),
    ('\u{2C00}', '\u{2FEF}'),
    ('\u{3001}', '\u{D7FF}'),
    ('\u{F900}', '\u{FDCF}'),
    ('\u{FDF0}', '\u{FFFD}'),
    ('\u{10000}', '\u{E0000}')
]

let NameCharUnicodeRange = [
    ('\u{B7}', '\u{B7}'),
    ('\u{300}', '\u{36F}'),
    ('\u{203F}', '\u{2040}')
]

extend BytesInputStream {
    func readName(): String {
        var (rune, runeSize) = peekRune()
        if (!isNameStartChar(rune)) {
            return ""
        }

        let oldIdx = idx
        let oldLen = len

        idx += runeSize
        len -= runeSize

        (rune, runeSize) = peekRune()
        while (isNameChar(rune)) {
            idx += runeSize
            len -= runeSize
            if (idx == buffer.size) {
                idx = 0
            }
            (rune, runeSize) = peekRune()
        }

        if (idx > oldIdx) {
            return unsafe { String.fromUtf8Unchecked(buffer.slice(oldIdx, oldLen - len)) }
        }

        let sb = StringBuilder()
        unsafe { sb.appendFromUtf8Unchecked(buffer.slice(oldIdx, buffer.size - oldIdx)) }
        unsafe { sb.appendFromUtf8Unchecked(buffer.slice(0, idx)) }
        return sb.toString()
    }

    /**
     * UTF-8:
     * 0xxx_xxxx
     * 110x_xxxx 10xx_xxxx
     * 1110_xxxx 10xx_xxxx 10xx_xxxx
     * 1111_0xxx 10xx_xxxx 10xx_xxxx 10xx_xxxx
     */
    func peekRune(): (Rune, Int64) {
        const trailingMask = 0b1011_1111u8
        const leadingMask2 = 0b0001_1111u8
        const leadingMask3 = 0b0000_1111u8
        const leadingMask4 = 0b0000_0111u8

        let b = this[0]
        return match {
            case (b & 0x80) == 0x00 => (Char(b), 1)
            case (b & 0xE0) == 0xC0 => (Char(UInt32(leadingMask2 & b) << 8 | UInt32(this[1])), 2)
            case (b & 0xF0) == 0xE0 => (Char(UInt32(leadingMask3 & b) << 16 | UInt32(this[1] & trailingMask) << 8 | UInt32(this[2])), 3)
            case (b & 0xF8) == 0xF0 => (Char(UInt32(leadingMask4 & b) << 24 | UInt32(this[1] & trailingMask) << 16 | UInt32(this[2] & trailingMask) << 8 | UInt32(this[3])), 4)
            case _ => throw XmlException("Failed to read Rune, by leader byte `${b}` at: `${this}`.")
        }
    }
}

func isNameStartChar(c: Rune): Bool {
    return match (c) {
        case ':' | '_' => true
        case _ => match {
            case ('a' <= c) && (c <= 'z') => true
            case ('A' <= c) && (c <= 'Z') => true
            case _ => 
                for ((min, max) in NameStartCharUnicodeRange where unicodeCheck(c, min, max)) {
                    return true
                }
                return false
        }
    }
}

func isNameChar(c: Rune): Bool {
    return match (c) {
        case ':' | '_' | '=' | '-' => true
        case _ => match {
            case ('a' <= c) && (c <= 'z') => true
            case ('A' <= c) && (c <= 'Z') => true
            case ('0' <= c) && (c <= '9') => true
            case _ =>
                for ((min, max) in NameCharUnicodeRange where unicodeCheck(c, min, max)) {
                    return true
                }
                for ((min, max) in NameStartCharUnicodeRange where unicodeCheck(c, min, max)) {
                    return true
                }
                return false
        }
    }
}

func unicodeCheck(rune: Rune, min: Rune, max: Rune): Bool {
    return (min <= rune) && (rune <= max)
}

func isWhitespace(b: Byte): Bool {
    return match(b) {
        case b' ' | b'\t' | b'\r' | b'\n' => true
        case _ => false
    }
}
