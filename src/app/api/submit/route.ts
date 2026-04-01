import { NextRequest, NextResponse } from 'next/server';
import { writeFile, readFile, mkdir, unlink } from 'fs/promises';
import { existsSync } from 'fs';
import path from 'path';

const UPLOAD_DIR = path.join(process.cwd(), 'uploads');
const DATA_FILE = path.join(process.cwd(), 'data', 'submissions.json');
const ALLOWED_TYPES = ['.doc', '.docx', '.pdf'];
const MAX_FILE_SIZE = 10 * 1024 * 1024;

async function getData() {
  try { 
    return existsSync(DATA_FILE) ? JSON.parse(await readFile(DATA_FILE, 'utf-8')) : []; 
  } catch { 
    return []; 
  }
}

async function saveData(data: any[]) {
  await mkdir(path.dirname(DATA_FILE), { recursive: true });
  await writeFile(DATA_FILE, JSON.stringify(data, null, 2));
}

export async function POST(request: NextRequest) {
  try {
    const formData = await request.formData();
    const file = formData.get('file') as File;
    const studentName = formData.get('studentName') as string;
    const studentId = formData.get('studentId') as string;
    const className = formData.get('className') as string;
    const homeworkTitle = formData.get('homeworkTitle') as string;
    const description = formData.get('description') as string || '';

    if (!file || !studentName || !studentId || !className || !homeworkTitle) {
      return NextResponse.json({ error: '请填写所有必填项' }, { status: 400 });
    }

    if (file.size > MAX_FILE_SIZE) {
      return NextResponse.json({ error: '文件大小不能超过10MB' }, { status: 400 });
    }

    const fileExt = file.name.substring(file.name.lastIndexOf('.')).toLowerCase();
    if (!ALLOWED_TYPES.includes(fileExt)) {
      return NextResponse.json({ error: '只支持 Word 文档(.doc, .docx) 和 PDF 文件' }, { status: 400 });
    }

    await mkdir(UPLOAD_DIR, { recursive: true });
    
    const newFileName = `${homeworkTitle}_${studentName}${fileExt}`;
    
    // 检查是否已有提交记录
    const data = await getData();
    const existingIndex = data.findIndex(
      (s: any) => s.studentName === studentName && s.homeworkTitle === homeworkTitle
    );
    
    // 如果存在，删除旧文件
    if (existingIndex !== -1) {
      const oldFile = data[existingIndex].filePath;
      try {
        await unlink(path.join(UPLOAD_DIR, oldFile));
      } catch {}
    }
    
    // 保存新文件
    const bytes = await file.arrayBuffer();
    await writeFile(path.join(UPLOAD_DIR, newFileName), Buffer.from(bytes));

    const submission = { 
      id: `sub_${Date.now()}`, 
      studentName, studentId, className, homeworkTitle, description, 
      fileName: newFileName, 
      filePath: newFileName, 
      submittedAt: new Date().toISOString() 
    };
    
    // 更新或新增记录
    if (existingIndex !== -1) {
      data[existingIndex] = submission;
    } else {
      data.unshift(submission);
    }
    
    await saveData(data);
    
    const message = existingIndex !== -1 ? '提交已更新！' : '提交成功！';
    return NextResponse.json({ success: true, message, submission, isUpdate: existingIndex !== -1 });
  } catch (error) {
    console.error('提交失败:', error);
    return NextResponse.json({ error: '提交失败' }, { status: 500 });
  }
}
