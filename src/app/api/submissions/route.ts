import { NextResponse } from 'next/server';
import { readFile } from 'fs/promises';
import { existsSync } from 'fs';
import path from 'path';

const DATA_FILE = path.join(process.cwd(), 'data', 'submissions.json');

export async function GET() {
  try {
    return NextResponse.json({ submissions: existsSync(DATA_FILE) ? JSON.parse(await readFile(DATA_FILE, 'utf-8')) : [] });
  } catch {
    return NextResponse.json({ submissions: [] });
  }
}
