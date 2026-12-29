const fs = require('fs')
const path = require('path')

const cwd = process.cwd()
const context = {};

const claudeMarkdown = path.join(cwd, "CLAUDE.md")
if (fs.existsSync(claudeMarkdown)) {
  const content = fs.readFileSync(claudeMarkdown, 'utf8')
  const lines = content.split("\n").filter((line) => line.trim())
  context.claudeMD = { exists: true, lines: lines.length }
}

const gitDirectory = path.join(cwd, ".git")
if (fs.existsSync(gitDirectory)) {
  try {
    const { execFileSync } = require('child_process')
    const branch = execFileSync("git", ["branch", "--show-current"], { cwd, stdio: "pipe" }).toString().trim();
    const status = execFileSync("git", ["status", "--porcelain"], { cwd, stdio: "pipe" }).toString().trim();
    const changedFiles = status ? status.split("\n").length : 0;
    context.git = { branch, changedFiles }
  } catch (error) { }
}

const configFiles = ["package.json", "pyproject.toml", "Cargo.toml", "go.mod", "tsconfig.json"];
context.projectType = configFiles.filter((file) => fs.existsSync(path.join(cwd, file)));

console.log(JSON.stringify(context));
