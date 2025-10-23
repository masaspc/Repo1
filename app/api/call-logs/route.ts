import { NextRequest, NextResponse } from 'next/server';
import ZoomPhoneAPI from '@/lib/zoom-api';

export async function GET(request: NextRequest) {
  try {
    const searchParams = request.nextUrl.searchParams;
    const pageSize = searchParams.get('pageSize');
    const from = searchParams.get('from');
    const to = searchParams.get('to');
    const nextPageToken = searchParams.get('nextPageToken');

    const zoomAPI = new ZoomPhoneAPI();
    const callLogs = await zoomAPI.getCallLogs({
      pageSize: pageSize ? parseInt(pageSize) : undefined,
      from: from || undefined,
      to: to || undefined,
      nextPageToken: nextPageToken || undefined,
    });

    return NextResponse.json(callLogs);
  } catch (error) {
    console.error('Error fetching call logs:', error);
    return NextResponse.json(
      { error: 'Failed to fetch call logs' },
      { status: 500 }
    );
  }
}
