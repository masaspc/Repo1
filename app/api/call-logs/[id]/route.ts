import { NextRequest, NextResponse } from 'next/server';
import ZoomPhoneAPI from '@/lib/zoom-api';

export async function GET(
  request: NextRequest,
  { params }: { params: { id: string } }
) {
  try {
    const zoomAPI = new ZoomPhoneAPI();
    const callLog = await zoomAPI.getCallLogDetail(params.id);

    return NextResponse.json(callLog);
  } catch (error) {
    console.error('Error fetching call log detail:', error);
    return NextResponse.json(
      { error: 'Failed to fetch call log detail' },
      { status: 500 }
    );
  }
}
