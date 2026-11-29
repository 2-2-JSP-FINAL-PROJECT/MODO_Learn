/* =====================================================================
   찜 스크립트 (현호작성) - 강의 상세 · 마이페이지 찜한 강의
   1. 선택 창(모달) 열기·닫기   2. 강의 상세 : ♡ 누르면 폴더 고르기 창
   3. 새 폴더 입력칸 펼치기     4. 마이페이지 : 폴더 ⋮ 메뉴
   5. 마이페이지 : 폴더 이동 (선택 모드)
   스크립트가 없어도 폼은 그대로 동작한다 (♡ = 기본 폴더에 찜)
   ===================================================================== */
document.addEventListener("DOMContentLoaded", function () {

	/* ---------- 1. 선택 창 (모달) ---------- */
	var opener = null;   // 창을 연 버튼 (닫으면 다시 여기로 초점)

	function focusables(box) {
		return Array.prototype.filter.call(
			box.querySelectorAll("button, [href], input:not([type=hidden]), select, textarea"),
			function (el) { return !el.disabled && el.offsetParent !== null; });
	}

	function openModal(modal, from) {
		if (!modal) return;
		opener = from || document.activeElement;

		// 연 버튼의 data-folder-id · data-folder-name 을 창 안 칸에 채운다 (이름 바꾸기·삭제)
		if (from) {
			modal.querySelectorAll("[data-fill]").forEach(function (el) {
				var value = from.getAttribute("data-" + el.getAttribute("data-fill")) || "";
				if ("value" in el && el.tagName !== "BUTTON") el.value = value; else el.textContent = value;
			});
		}
		clearTimeout(modal.hideTimer);
		modal.hidden = false;
		modal.offsetHeight;                 // 보이게 한 뒤 한 번 그려야 아래 -> 위 transition 이 동작한다
		modal.classList.add("is-open");
		var first = modal.querySelector("[autofocus]") || focusables(modal.querySelector(".modal-dialog"))[0];
		if (first) first.focus({ preventScroll: true });
	}

	function closeModal(modal) {
		if (!modal || modal.hidden || !modal.classList.contains("is-open")) return;
		// 아래로 내려간 뒤(0.3초) 숨긴다 (움직임 끄기면 바로 내려가 있음)
		modal.classList.remove("is-open");
		modal.hideTimer = setTimeout(function () { modal.hidden = true; }, 300);
		// ⋮ 메뉴 안 버튼으로 열었으면 메뉴가 닫혀 있으니 ⋮ 버튼으로 돌아간다
		if (opener && opener.offsetParent === null) {
			var row = opener.closest(".folder-row");
			opener = row ? row.querySelector(".js-folder-menu") : null;
		}
		if (opener && opener.focus) opener.focus();
		opener = null;
	}

	document.addEventListener("click", function (e) {
		var openBtn = e.target.closest("[data-modal-open]");
		if (openBtn && !openBtn.disabled) {
			e.preventDefault();
			openModal(document.getElementById(openBtn.getAttribute("data-modal-open")), openBtn);
			return;
		}
		var closeBtn = e.target.closest("[data-modal-close]");
		if (closeBtn) closeModal(closeBtn.closest(".modal"));
	});

	document.addEventListener("keydown", function (e) {
		var modal = document.querySelector(".modal.is-open");
		if (!modal) return;

		if (e.key === "Escape") {
			closeModal(modal);
			return;
		}
		// Tab 으로 창 밖으로 나가지 않게
		if (e.key === "Tab") {
			var list = focusables(modal.querySelector(".modal-dialog"));
			if (list.length === 0) return;
			var first = list[0], last = list[list.length - 1];
			if (e.shiftKey && document.activeElement === first) { e.preventDefault(); last.focus(); }
			else if (!e.shiftKey && document.activeElement === last) { e.preventDefault(); first.focus(); }
		}
	});

	/* ---------- 2. 강의 상세 : 찜 안 한 강의의 ♡ -> 폴더 고르기 창 ---------- */
	var favForm = document.querySelector(".js-fav-toggle");
	var favModal = document.getElementById("fav-modal");
	if (favForm && favModal) {
		favForm.addEventListener("submit", function (e) {
			if (favForm.getAttribute("data-favorite") === "true") return;   // 찜 해제는 바로 보냄
			e.preventDefault();
			openModal(favModal, favForm.querySelector("button"));
		});
	}

	/* ---------- 3. 새 폴더 입력칸 펼치기 ---------- */
	document.querySelectorAll(".folder-new-toggle").forEach(function (btn) {
		btn.addEventListener("click", function () {
			var form = document.getElementById(btn.getAttribute("aria-controls"));
			if (!form) return;
			form.hidden = false;
			btn.setAttribute("aria-expanded", "true");
			btn.hidden = true;
			var input = form.querySelector("input[type=text]");
			if (input) input.focus();
		});
	});

	/* ---------- 4. 마이페이지 : 폴더 ⋮ 메뉴 ---------- */
	var menuBtns = document.querySelectorAll(".js-folder-menu");

	function closeMenus(except) {
		menuBtns.forEach(function (b) {
			if (b === except) return;
			b.setAttribute("aria-expanded", "false");
			var m = document.getElementById(b.getAttribute("aria-controls"));
			if (m) m.hidden = true;
		});
	}

	menuBtns.forEach(function (btn) {
		btn.addEventListener("click", function () {
			var menu = document.getElementById(btn.getAttribute("aria-controls"));
			var open = btn.getAttribute("aria-expanded") !== "true";
			closeMenus(btn);
			btn.setAttribute("aria-expanded", open ? "true" : "false");
			if (menu) {
				menu.hidden = !open;
				if (open) { var first = menu.querySelector("button"); if (first) first.focus(); }
			}
		});
	});

	document.addEventListener("click", function (e) {
		// 메뉴 밖을 누르거나, 메뉴에서 창(이름 바꾸기·삭제)을 열면 메뉴를 닫는다
		if (!e.target.closest(".folder-row") || e.target.closest("[data-modal-open]")) closeMenus(null);
	});
	document.addEventListener("keydown", function (e) {
		if (e.key !== "Escape") return;
		var openBtn = document.querySelector('.js-folder-menu[aria-expanded="true"]');
		if (openBtn) { closeMenus(null); openBtn.focus(); }
	});

	/* ---------- 5. 마이페이지 : 폴더 이동 (선택 모드) ---------- */
	var panel = document.getElementById("fav-panel");
	if (panel) {
		var startBtn = document.getElementById("fav-select-start");
		var normalBar = document.getElementById("fav-actions-normal");
		var selectBar = document.getElementById("fav-actions-select");
		var countEl = document.getElementById("fav-select-count");
		var moveBtn = document.getElementById("fav-move-open");
		var moveCount = document.getElementById("fav-move-count");
		var checks = panel.querySelectorAll(".fav-check input");

		function checkedCount() {
			return Array.prototype.filter.call(checks, function (c) { return c.checked; }).length;
		}
		function update() {
			var n = checkedCount();
			if (countEl) countEl.textContent = n;
			if (moveCount) moveCount.textContent = n;
			if (moveBtn) moveBtn.disabled = n === 0;
			checks.forEach(function (c) { c.closest(".fav-card").classList.toggle("is-selected", c.checked); });
		}
		function setSelecting(on) {
			panel.classList.toggle("is-selecting", on);
			panel.querySelectorAll(".fav-check").forEach(function (l) { l.hidden = !on; });
			if (normalBar) normalBar.hidden = on;
			if (selectBar) selectBar.hidden = !on;
			if (!on) checks.forEach(function (c) { c.checked = false; });
			update();
			if (on && checks[0]) checks[0].focus();
			if (!on && startBtn) startBtn.focus();
		}

		if (startBtn) startBtn.addEventListener("click", function () { setSelecting(true); });
		var cancelBtn = document.getElementById("fav-select-cancel");
		if (cancelBtn) cancelBtn.addEventListener("click", function () { setSelecting(false); });
		checks.forEach(function (c) { c.addEventListener("change", update); });

		// 이동 창의 "이동" 버튼 : 옮길 폴더를 골라야 누를 수 있다
		var moveForm = document.getElementById("fav-move-form");
		if (moveForm) {
			var submit = moveForm.querySelector("[type=submit]");
			moveForm.addEventListener("change", function () {
				if (submit) submit.disabled = !moveForm.querySelector("input[name=targetFolderId]:checked");
			});
		}
	}
});
