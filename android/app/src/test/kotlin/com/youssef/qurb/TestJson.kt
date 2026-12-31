package com.youssef.qurb

/**
 * Reads the JSON files of the app in unit tests, where Android's own reader does not run. Objects become maps and
 * arrays become lists. It only knows what our scripts write.
 */
class TestJson private constructor(private val text: String) {
    private var at = 0

    private fun value(): Any = when (next()) {
        '{' -> buildMap { list('}') { put(value() as String, skip(':').let { value() }) } }
        '[' -> buildList { list(']') { add(value()) } }
        '"' -> string()
        else -> Regex("-?\\d+").matchAt(text, at)!!.value.also { at += it.length }.toInt()
    }

    private fun list(end: Char, item: () -> Unit) {
        at++
        while (next() != end) {
            item()
            if (next() == ',') at++
        }
        at++
    }

    private fun string(): String = buildString {
        at++
        while (text[at] != '"') {
            if (text[at] != '\\') {
                append(text[at++])
                continue
            }
            when (val escaped = text[at + 1]) {
                'n' -> append('\n')
                'u' -> append(text.substring(at + 2, at + 6).toInt(16).toChar()).also { at += 4 }
                '"', '\\', '/' -> append(escaped)
                else -> error("Unknown escape $escaped")
            }
            at += 2
        }
        at++
    }

    private fun next(): Char {
        while (text[at].isWhitespace()) at++
        return text[at]
    }

    private fun skip(expected: Char) = check(next() == expected).also { at++ }

    companion object {
        fun read(text: String): Any = TestJson(text).value()
    }
}
