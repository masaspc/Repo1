import { NextRequest, NextResponse } from 'next/server';
import ZoomPhoneAPI from '@/lib/zoom-api';

export async function GET(
  request: NextRequest,
  { params }: { params: { id: string } }
) {
  try {
    const zoomAPI = new ZoomPhoneAPI();
    const transcript = await zoomAPI.getRecordingTranscript(params.id);

    return NextResponse.json(transcript);
  } catch (error) {
    console.error('Error fetching recording transcript:', error);
    return NextResponse.json(
      { error: 'Failed to fetch recording transcript' },
      { status: 500 }
    );
  }
}
