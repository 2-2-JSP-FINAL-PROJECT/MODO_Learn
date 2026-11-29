package com.modo.common.util;

import java.util.regex.Matcher;
import java.util.regex.Pattern;

// 현호작성
// 유튜브 주소 처리 (LectureService, SuggestionService 공통)
public class YoutubeUtil {

	// 영상 ID(11자리) : watch?v= / youtu.be/ / embed/ / shorts/
	private static final Pattern YOUTUBE_ID =
			Pattern.compile("(?:v=|youtu\\.be/|embed/|shorts/)([A-Za-z0-9_-]{11})");

	private YoutubeUtil() {}

	// 유튜브 주소에서 영상 ID 꺼내기 (못 찾으면 null)
	public static String findVideoId(String url) {
		if (url == null) return null;

		Matcher m = YOUTUBE_ID.matcher(url);
		return m.find() ? m.group(1) : null;
	}
}
