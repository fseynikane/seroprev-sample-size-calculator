import fs from "node:fs/promises";
import { Workbook, SpreadsheetFile } from "@oai/artifact-tool";

const out = "inst/templates/population_template.xlsx";
const wb = Workbook.create();
const instructions = wb.worksheets.add("Instructions");
instructions.showGridLines = false;
instructions.getRange("A1:D1").merge();
instructions.getRange("A1").values = [["BamakoSeroSampleDesigner — modèle de population"]];
instructions.getRange("A3:B11").values = [
  ["Usage", "Remplir Population_Matrix puis enregistrer en XLSX ou CSV."],
  ["Format principal", "Tranches d'âge en lignes ; communes/sites en colonnes."],
  ["Première colonne", "age_group (ex. 1-9, 10-19, 20-39, 40-59, 60-69, 70-79, 80+)."],
  ["Colonnes suivantes", "Un nom de commune, cercle, région ou site par colonne."],
  ["Valeurs", "Population numérique, entière, strictement positive ; aucune cellule vide."],
  ["Niveau", "Le niveau géographique est sélectionné dans l'application ; les noms ne sont pas codés en dur."],
  ["Format alternatif", "Le format long commune, age_group, population reste accepté."],
  ["Sites ciblés", "Un fichier séparé peut contenir une colonne commune, site, CSCom ou name."],
  ["Attention", "Ne pas mélanger des dénominateurs régionaux et communaux dans la même matrice."]
];
instructions.getRange("A1:D1").format = { fill: "#176B65", font: { color: "#FFFFFF", bold: true, size: 14 }, horizontalAlignment: "center" };
instructions.getRange("A3:A11").format = { fill: "#E8F3F1", font: { bold: true } };
instructions.getRange("A1:D11").format.wrapText = true;
instructions.getRange("A:A").format.columnWidth = 24;
instructions.getRange("B:B").format.columnWidth = 96;

const matrix = wb.worksheets.add("Population_Matrix");
matrix.showGridLines = false;
const ages = ["age_group", "1-9", "10-19", "20-39", "40-59", "60-69", "70-79", "80+"];
const communes = ["Commune I", "Commune II", "Commune III", "Commune IV", "Commune V", "Commune VI"];
matrix.getRange("A1:G8").values = [
  ["age_group", ...communes],
  ["1-9", null, null, null, null, null, null],
  ["10-19", null, null, null, null, null, null],
  ["20-39", null, null, null, null, null, null],
  ["40-59", null, null, null, null, null, null],
  ["60-69", null, null, null, null, null, null],
  ["70-79", null, null, null, null, null, null],
  ["80+", null, null, null, null, null, null]
];
matrix.getRange("A1:G1").format = { fill: "#176B65", font: { color: "#FFFFFF", bold: true }, horizontalAlignment: "center" };
matrix.getRange("A1:G8").format.borders = { preset: "all", style: "thin", color: "#D9D9D9" };
matrix.getRange("A2:A8").format = { fill: "#E8F3F1", font: { bold: true } };
matrix.getRange("B2:G8").format.numberFormat = "#,##0";
matrix.getRange("A:G").format.columnWidth = 18;
matrix.freezePanes.freezeRows(1); matrix.freezePanes.freezeColumns(1);

const sites = wb.worksheets.add("Sites_Cibles");
sites.showGridLines = false;
sites.getRange("A1:E6").values = [
  ["level", "site", "parent", "selected_for_study", "source"],
  ["commune", "Commune I", "District de Bamako", true, "À renseigner"],
  ["commune", "Commune II", "District de Bamako", true, "À renseigner"],
  ["cercle", "Cercle exemple", "Région exemple", true, "À renseigner"],
  ["region", "Région exemple", "Mali", true, "À renseigner"],
  ["pays", "Mali", null, true, "À renseigner"]
];
sites.getRange("A1:E1").format = { fill: "#176B65", font: { color: "#FFFFFF", bold: true } };
sites.getRange("A1:E6").format.borders = { preset: "all", style: "thin", color: "#D9D9D9" };
sites.getRange("A:E").format.columnWidth = 24;
sites.freezePanes.freezeRows(1);

await fs.mkdir("inst/templates", { recursive: true });
const blob = await SpreadsheetFile.exportXlsx(wb);
await blob.save(out);
const check = await wb.inspect({ kind: "sheet,region", maxChars: 2500, tableMaxRows: 10, tableMaxCols: 10 });
console.log(check.ndjson);
const preview = await wb.render({ sheetName: "Population_Matrix", autoCrop: "all", scale: 1, format: "png" });
await fs.writeFile("tmp/population_matrix_preview.png", new Uint8Array(await preview.arrayBuffer()));
