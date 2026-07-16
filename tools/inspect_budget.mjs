import fs from "node:fs/promises";
import { FileBlob, SpreadsheetFile } from "@oai/artifact-tool";
const input = process.argv[2];
const outdir = process.argv[3];
await fs.mkdir(outdir,{recursive:true});
const wb = await SpreadsheetFile.importXlsx(await FileBlob.load(input));
const overview = await wb.inspect({kind:"workbook,sheet,table",maxChars:12000,tableMaxRows:30,tableMaxCols:16,tableMaxCellChars:160});
await fs.writeFile(`${outdir}/budget_inspect.ndjson`,overview.ndjson,"utf8");
const sheets = wb.worksheets.items;
for (let i=0;i<sheets.length;i++) {
  const blob = await wb.render({sheetName:sheets[i].name,autoCrop:"all",scale:1,format:"png"});
  await fs.writeFile(`${outdir}/sheet-${i+1}.png`,new Uint8Array(await blob.arrayBuffer()));
}
console.log(overview.ndjson);
