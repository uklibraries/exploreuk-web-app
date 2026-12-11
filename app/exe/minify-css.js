import { readFileSync, writeFileSync } from 'node:fs';
import { transform } from 'lightningcss';

const input = 'assets/css/styles.css';
const output = 'assets/css/styles.min.css';

const { code } = transform({
  filename: input,
  code: readFileSync(input),
  minify: true,
});

writeFileSync(output, code);
