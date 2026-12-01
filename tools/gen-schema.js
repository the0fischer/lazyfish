// pnpm schema : extracts every profile setting (section, key, default, type) from the AHK
// backend into config/schema/settings.schema.json and config/defaults/Default.ini.
// Use the schema as the field list when building screens in Figma / React.
const fs = require('fs')
const { rel, log } = require('./lib')

const src = fs.readFileSync(rel('backend', 'src', 'app', 'startup', 'bootstrap', '01_bootstrapPart.ahk'), 'utf8')
const re = /\[\s*"([^"]+)"\s*,\s*"([^"]+)"\s*,\s*"((?:[^"]|"")*)"\s*,\s*"([^"]+)"\s*\]/g

const fields = []
let m
while ((m = re.exec(src))) {
  fields.push({ section: m[1], key: m[2], default: m[3].replace(/""/g, '"'), type: m[4] })
}

if (fields.length === 0) throw new Error('no fields found - did the bootstrap file change?')

const bySection = {}
for (const f of fields) (bySection[f.section] ||= []).push(f.key)

fs.mkdirSync(rel('config', 'schema'), { recursive: true })
fs.writeFileSync(
  rel('config', 'schema', 'settings.schema.json'),
  JSON.stringify({ generatedFrom: 'backend/src/app/startup/bootstrap/01_bootstrapPart.ahk', count: fields.length, sections: bySection, fields }, null, 2) + '\n',
)

let ini = ''
let current = ''
for (const f of fields) {
  if (f.section !== current) {
    ini += `${ini ? '\n' : ''}[${f.section}]\n`
    current = f.section
  }
  ini += `${f.key}=${f.default}\n`
}
fs.mkdirSync(rel('config', 'defaults'), { recursive: true })
fs.writeFileSync(rel('config', 'defaults', 'Default.ini'), ini)

log(`wrote ${fields.length} fields in ${Object.keys(bySection).length} sections`)
