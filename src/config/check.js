// SPDX-License-Identifier: GPL-3.0-or-later
// Reads a settings file against its schema (src/schema): what is missing gets
// its default, and what is wrong is reported and left at its default.
.pragma library

// Puts what the schema describes only once in every place that refers to it.
function resolved(part, schema = part) {
    if (typeof part !== "object")
        return part;
    if (Array.isArray(part))
        return part.map(p => resolved(p, schema));
    const out = {};
    for (const key in part)
        out[key] = resolved(part[key], schema);
    return part.$ref ? Object.assign({}, resolved(schema.definitions[part.$ref.split("/").pop()], schema), out) : out;
}

function defaults(schema) {
    if (!schema.properties)
        return Object.assign({}, schema.default);
    const out = {};
    for (const key in schema.properties) {
        const option = schema.properties[key];
        out[key] = option.type === "object" ? defaults(option) : option.default;
    }
    return out;
}

// Returns { values, problems }; a problem is { line, message }.
function read(schema, data, text) {
    const problems = [];
    const report = (path, message) => problems.push({
        line: lineOf(text, path) || lineOf(text, path.slice(0, -1)),     // in { } it is on the line of the whole
        message
    });
    return { values: readTable(schema, data, [], report), problems };
}

function readTable(schema, data, path, report) {
    const out = defaults(schema);
    for (const key in data) {
        const here = path.concat(key);
        const option = schema.properties ? schema.properties[key] : schema.additionalProperties;
        if (!option) {
            const near = nearest(key, Object.keys(schema.properties));
            report(here, `unknown option "${key}"` + (near ? `, did you mean "${near}"?` : ""));
            continue;
        }
        const value = data[key];
        if (option.type === "object" && typeOf(value) === "object") {
            out[key] = readTable(option, value, here, report);
            continue;
        }
        const wrong = mistake(option, value);
        if (wrong)
            report(here, `"${key}" ${wrong}`);
        else
            out[key] = value;
    }
    return out;
}

// What is wrong with a value, or "".
function mistake(option, value) {
    const type = typeOf(value);
    if (option.anyOf) {
        if (option.anyOf.some(o => mistake(o, value) === ""))
            return "";
        const other = option.anyOf.find(o => o.examples);
        return mistake(option.anyOf.find(o => o.type === type) ?? option.anyOf[0], value)
            + (other ? `, or your own, such as "${other.examples[0]}"` : "");
    }
    const wanted = {
        string: "has to be text in quotes",
        number: "has to be a number",
        integer: "has to be a whole number",
        boolean: "has to be true or false",
        array: "has to be a list in [ ]",
        object: "is a section, written as [name]"
    }[option.type];

    if (option.type === "integer" ? type !== "number" || value % 1 !== 0 : type !== option.type)
        return wanted;
    if (option.enum && !option.enum.includes(value))
        return `can't be "${value}"; it can be ${option.enum.join(", ")}`;
    if (option.pattern && !new RegExp(option.pattern).test(value))
        return `can't be "${value}"; it has to look like "${option.examples?.[0] ?? option.default}"`;
    if (option.minimum !== undefined && value < option.minimum)
        return `has to be at least ${option.minimum}`;
    if (option.maximum !== undefined && value > option.maximum)
        return `can be at most ${option.maximum}`;
    if (type === "array") {
        for (const item of value) {
            const wrong = mistake(option.items, item);
            if (wrong)
                return wrong;
        }
    }
    return "";
}

function typeOf(value) {
    return Array.isArray(value) ? "array" : typeof value;
}

// The line an option is on, from 1, or 0 when it can't be found.
function lineOf(text, path) {
    const plain = s => s.trim().replace(/\s*\.\s*/g, ".").replace(/["']/g, "");
    const wanted = path.join(".");
    const lines = text.split("\n");
    let table = "";
    for (let i = 0; i < lines.length; i++) {
        const header = lines[i].match(/^\s*\[+([^\]]+)\]/);
        const key = lines[i].match(/^\s*("[^"]*"|'[^']*'|[^=#\[]+?)\s*=/);
        if (header)
            table = plain(header[1]) + ".";
        if (header && table === wanted + "." || key && table + plain(key[1]) === wanted)
            return i + 1;
    }
    return 0;
}

function nearest(word, words) {
    let best = "", least = Math.max(2, Math.floor(word.length / 3)) + 1;
    for (const w of words) {
        const d = distance(word, w);
        if (d < least) {
            least = d;
            best = w;
        }
    }
    return best;
}

// How many letters have to change to turn a into b.
function distance(a, b) {
    let row = Array.from({ length: b.length + 1 }, (_, i) => i);
    for (let i = 1; i <= a.length; i++) {
        const next = [i];
        for (let j = 1; j <= b.length; j++)
            next[j] = Math.min(row[j] + 1, next[j - 1] + 1, row[j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1));
        row = next;
    }
    return row[b.length];
}
