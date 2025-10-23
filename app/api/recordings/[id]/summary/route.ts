import { NextRequest, NextResponse } from 'next/server';
import ZoomPhoneAPI from '@/lib/zoom-api';

export async function GET(
  request: NextRequest,
  { params }: { params: { id: string } }
) {
  try {
    const zoomAPI = new ZoomPhoneAPI();
    const summary = await zoomAPI.getRecordingSummary(params.id);

    return NextResponse.json(summary);
  } catch (error) {
    console.error('Error fetching recording summary:', error);
    return NextResponse.json(
      { error: 'Failed to fetch recording summary' },
      { status: 500 }
    );
  }
}
