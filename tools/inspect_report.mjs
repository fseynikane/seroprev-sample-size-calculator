import {FileBlob, SpreadsheetFile} from '@oai/artifact-tool'; import fs from 'node:fs/promises';
const wb=await SpreadsheetFile.importXlsx(await FileBlob.load('reports/Bamako_R01_Sampling_Report.xlsx'));
console.log((await wb.inspect({kind:'sheet,region',maxChars:6000,tableMaxRows:8,tableMaxCols:10})).ndjson);
for (const sheetName of ['README','Scenario_Analysis']) {
  try {
    const blob=await wb.render({sheetName,autoCrop:'all',scale:1,format:'png'});
    await fs.writeFile(`tmp/qa_excel_${sheetName}.png`,new Uint8Array(await blob.arrayBuffer()));
  } catch (e) {
    console.error(`render skipped for ${sheetName}: ${e.message}`);
  }
}
