
/* =====================================
   1. KHAI BÁO GIÁ PHÒNG VÀ BIẾN
===================================== */

const roomPrices = {
    P001: 1200000,
    P002: 1600000,
    P003: 3500000,
    P004: 1800000,
    P005: 2800000
};

let currentBooking = null;


/* =====================================
   2. LẤY VÀ LƯU DỮ LIỆU
===================================== */

function getBookings() {
    return JSON.parse(localStorage.getItem("bookings")) || [];
}

function saveBookings(bookings) {
    localStorage.setItem("bookings", JSON.stringify(bookings));
}

function formatMoney(amount) {
    return Number(amount).toLocaleString("vi-VN") + " VNĐ";
}

function escapeHTML(value) {
    return String(value ?? "").replace(/[&<>"']/g, function (char) {
        return {
            "&": "&amp;",
            "<": "&lt;",
            ">": "&gt;",
            '"': "&quot;",
            "'": "&#039;"
        }[char];
    });
}

function generateBookingCode() {
    const bookings = getBookings();

    const maxNumber = bookings.reduce((max, booking) => {
        const number = Number(
            String(booking.bookingCode || "").replace("DP", "")
        ) || 0;

        return Math.max(max, number);
    }, 0);

    return "DP" + String(maxNumber + 1).padStart(4, "0");
}


/* =====================================
   3. CHUYỂN ĐỔI TRANG
===================================== */

function showPage(page, event) {
    document.querySelectorAll(".page").forEach(item => {
        item.classList.remove("active-page");
    });

    document.querySelectorAll("nav a").forEach(item => {
        item.classList.remove("active");
    });

    const selectedPage = document.getElementById(page);

    if (!selectedPage) return;

    selectedPage.classList.add("active-page");

    if (event) {
        event.preventDefault();
        event.currentTarget.classList.add("active");
    } else {
        document.querySelectorAll("nav a").forEach(link => {
            if (link.getAttribute("onclick")?.includes(page)) {
                link.classList.add("active");
            }
        });
    }

    if (page === "listPage") {
        renderBookingList();
    }
}


/* =====================================
   4. TÍNH SỐ NGÀY LƯU TRÚ
===================================== */

function calculateDays() {
    const checkin = document.getElementById("checkin").value;
    const checkout = document.getElementById("checkout").value;

    if (!checkin || !checkout) return 0;

    const start = new Date(checkin + "T00:00:00");
    const end = new Date(checkout + "T00:00:00");

    return Math.round(
        (end - start) / (1000 * 60 * 60 * 24)
    );
}


/* =====================================
   5. CẬP NHẬT TÓM TẮT ĐẶT PHÒNG
===================================== */

function updateBookingSummary() {
    const customer = document.getElementById("customer").value;
    const room = document.getElementById("room").value;
    const guests = Number(document.getElementById("guestCount").value) || 1;

    const days = calculateDays();
    const price = roomPrices[room] || 0;
    const total = days > 0 ? days * price : 0;

    document.getElementById("sumCustomer").textContent =
        customer || "---";

    document.getElementById("sumGuests").textContent = guests;

    document.getElementById("sumRoom").textContent =
        room || "---";

    document.getElementById("sumDays").textContent =
        days > 0 ? days + " đêm" : "0 đêm";

    document.getElementById("sumPrice").textContent =
        formatMoney(total);
}

document.getElementById("customer").addEventListener(
    "input", updateBookingSummary
);

document.getElementById("guestCount").addEventListener(
    "input", updateBookingSummary
);

document.getElementById("room").addEventListener(
    "change", updateBookingSummary
);

document.getElementById("checkin").addEventListener(
    "change", updateBookingSummary
);

document.getElementById("checkout").addEventListener(
    "change", updateBookingSummary
);


/* =====================================
   6. KIỂM TRA PHÒNG BỊ TRÙNG LỊCH
===================================== */

function isRoomAvailable(room, checkin, checkout, ignoreId = null) {
    const bookings = getBookings();

    return !bookings.some(item => {
        if (item.id === ignoreId) return false;

        if (item.room !== room) return false;

        if (
            item.status === "Đã hủy" ||
            item.status === "Hoàn tất"
        ) {
            return false;
        }

        return checkin < item.checkout &&
               checkout > item.checkin;
    });
}


/* =====================================
   7. ĐẶT PHÒNG MỚI
===================================== */

function saveBooking() {
    const customer = document.getElementById("customer").value.trim();
    const room = document.getElementById("room").value;
    const guests = Number(document.getElementById("guestCount").value);
    const checkin = document.getElementById("checkin").value;
    const checkout = document.getElementById("checkout").value;

    const days = calculateDays();

    if (!customer || !room || !checkin || !checkout) {
        alert("Vui lòng nhập đầy đủ thông tin!");
        return;
    }

    if (!Number.isInteger(guests) || guests < 1) {
        alert("Số lượng khách phải từ 1 trở lên!");
        return;
    }

    if (days <= 0) {
        alert("Ngày trả phòng phải sau ngày nhận phòng!");
        return;
    }

    if (!isRoomAvailable(room, checkin, checkout)) {
        alert("Phòng đã có lịch đặt trong khoảng thời gian này!");
        return;
    }

    const price = roomPrices[room];

    const newBooking = {
        id: Date.now(),
        bookingCode: generateBookingCode(),
        customer: customer,
        room: room,
        guests: guests,
        checkin: checkin,
        checkout: checkout,
        days: days,
        price: price,
        total: days * price,
        status: "Chờ nhận phòng",
        roomStatus: "Đã đặt",
        checkinTime: null,
        checkoutTime: null
    };

    const bookings = getBookings();

    bookings.push(newBooking);

    saveBookings(bookings);

    alert(
        "Đặt phòng thành công!\n" +
        "Mã phiếu: " + newBooking.bookingCode
    );

    resetBooking();
}


/* =====================================
   8. LÀM MỚI FORM ĐẶT PHÒNG
===================================== */

function resetBooking() {
    document.getElementById("customer").value = "";
    document.getElementById("room").value = "";
    document.getElementById("guestCount").value = 1;
    document.getElementById("checkin").value = "";
    document.getElementById("checkout").value = "";

    updateBookingSummary();
}


/* =====================================
   9. HIỂN THỊ DANH SÁCH ĐẶT PHÒNG
===================================== */

function renderBookingList() {
    const tbody = document.getElementById("bookingList");

    const keyword = document.getElementById(
        "searchBookingInput"
    ).value.trim().toLowerCase();

    const bookings = getBookings();

    const filtered = bookings.filter(item => {
        return (
            String(item.bookingCode || "").toLowerCase().includes(keyword) ||
            String(item.customer || "").toLowerCase().includes(keyword) ||
            String(item.room || "").toLowerCase().includes(keyword)
        );
    });

    if (filtered.length === 0) {
        tbody.innerHTML = `
            <tr>
                <td colspan="8" style="text-align:center">
                    Không tìm thấy phiếu đặt phòng
                </td>
            </tr>
        `;
        return;
    }

    tbody.innerHTML = filtered.map(item => `
        <tr>
            <td>${escapeHTML(item.bookingCode)}</td>
            <td>${escapeHTML(item.customer)}</td>
            <td>${escapeHTML(item.room)}</td>
            <td>${item.guests || 1}</td>
            <td>${escapeHTML(item.checkin)}</td>
            <td>${escapeHTML(item.checkout)}</td>
            <td>${escapeHTML(item.status)}</td>
            <td>
                <button class="btn-primary"
                    onclick="viewBooking(${item.id})">
                    Xem
                </button>

                <button class="btn-primary"
                    onclick="editBooking(${item.id})">
                    Sửa
                </button>

                <button class="btn-cancel"
                    onclick="cancelBooking(${item.id})">
                    Hủy
                </button>
            </td>
        </tr>
    `).join("");
}


/* =====================================
   10. XEM CHI TIẾT PHIẾU ĐẶT PHÒNG
===================================== */

function viewBooking(id) {
    const booking = getBookings().find(item => item.id === id);

    if (!booking) {
        alert("Không tìm thấy phiếu đặt phòng!");
        return;
    }

    alert(
        "CHI TIẾT ĐẶT PHÒNG\n\n" +
        "Mã phiếu: " + booking.bookingCode + "\n" +
        "Khách hàng: " + booking.customer + "\n" +
        "Phòng: " + booking.room + "\n" +
        "Số khách: " + booking.guests + "\n" +
        "Ngày nhận: " + booking.checkin + "\n" +
        "Ngày trả: " + booking.checkout + "\n" +
        "Số đêm: " + booking.days + "\n" +
        "Tổng tiền: " + formatMoney(booking.total) + "\n" +
        "Trạng thái: " + booking.status
    );
}


/* =====================================
   11. CHỈNH SỬA PHIẾU ĐẶT PHÒNG
===================================== */

function editBooking(id) {
    const bookings = getBookings();

    const index = bookings.findIndex(item => item.id === id);

    if (index === -1) {
        alert("Không tìm thấy phiếu đặt phòng!");
        return;
    }

    const booking = bookings[index];

    if (booking.status !== "Chờ nhận phòng") {
        alert("Chỉ được sửa phiếu đang chờ nhận phòng!");
        return;
    }

    const customer = prompt(
        "Nhập tên khách hàng:",
        booking.customer
    );

    if (customer === null) return;

    const guestsInput = prompt(
        "Nhập số lượng khách:",
        booking.guests
    );

    if (guestsInput === null) return;

    const guests = Number(guestsInput);

    if (!customer.trim() || !Number.isInteger(guests) || guests < 1) {
        alert("Thông tin nhập không hợp lệ!");
        return;
    }

    const newCheckin = prompt(
        "Nhập ngày nhận phòng (YYYY-MM-DD):",
        booking.checkin
    );

    if (newCheckin === null) return;

    const newCheckout = prompt(
        "Nhập ngày trả phòng (YYYY-MM-DD):",
        booking.checkout
    );

    if (newCheckout === null) return;

    const start = new Date(newCheckin + "T00:00:00");
    const end = new Date(newCheckout + "T00:00:00");

    const days = Math.round(
        (end - start) / (1000 * 60 * 60 * 24)
    );

    if (
        isNaN(start.getTime()) ||
        isNaN(end.getTime()) ||
        days <= 0
    ) {
        alert("Ngày nhận và trả phòng không hợp lệ!");
        return;
    }

    if (!isRoomAvailable(
        booking.room,
        newCheckin,
        newCheckout,
        id
    )) {
        alert("Phòng đã có lịch đặt trong khoảng thời gian này!");
        return;
    }

    bookings[index].customer = customer.trim();
    bookings[index].guests = guests;
    bookings[index].checkin = newCheckin;
    bookings[index].checkout = newCheckout;
    bookings[index].days = days;
    bookings[index].total = days * bookings[index].price;

    saveBookings(bookings);

    alert("Cập nhật đặt phòng thành công!");

    renderBookingList();
}


/* =====================================
   12. HỦY PHIẾU ĐẶT PHÒNG
===================================== */

function cancelBooking(id) {
    const bookings = getBookings();

    const index = bookings.findIndex(item => item.id === id);

    if (index === -1) {
        alert("Không tìm thấy phiếu đặt phòng!");
        return;
    }

    if (bookings[index].status !== "Chờ nhận phòng") {
        alert("Không thể hủy phiếu đã nhận phòng hoặc hoàn tất!");
        return;
    }

    const answer = confirm(
        "Bạn có chắc chắn muốn hủy phiếu " +
        bookings[index].bookingCode + "?"
    );

    if (!answer) return;

    bookings[index].status = "Đã hủy";
    bookings[index].roomStatus = "Trống";

    saveBookings(bookings);

    alert("Hủy đặt phòng thành công!");

    renderBookingList();
}


/* =====================================
   13. TÌM KIẾM PHIẾU ĐỂ NHẬN / TRẢ PHÒNG
===================================== */

function searchBooking() {
    const keyword = document.getElementById(
        "searchRoom"
    ).value.trim().toLowerCase();

    if (!keyword) {
        alert("Vui lòng nhập mã phiếu hoặc mã phòng!");
        return;
    }

    const bookings = getBookings();

    const booking = bookings.find(item => {
        return (
            String(item.bookingCode || "").toLowerCase() === keyword ||
            String(item.room || "").toLowerCase() === keyword
        ) && (
            item.status === "Chờ nhận phòng" ||
            item.status === "Đang lưu trú"
        );
    });

    if (!booking) {
        alert("Không tìm thấy phiếu đặt phòng phù hợp!");
        clearCheckout();
        return;
    }

    currentBooking = booking;

    displayCheckout(booking);
}


/* =====================================
   14. HIỂN THỊ THÔNG TIN LƯU TRÚ
===================================== */

function displayCheckout(booking) {
    document.getElementById("outBookingId").textContent =
        booking.bookingCode;

    document.getElementById("outCustomer").textContent =
        booking.customer;

    document.getElementById("outGuests").textContent =
        booking.guests;

    document.getElementById("outRoom").textContent =
        booking.room;

    document.getElementById("outDate").textContent =
        booking.checkin + " / " + booking.checkout;

    document.getElementById("outStatus").textContent =
        booking.status;

    document.getElementById("outRoomPrice").textContent =
        formatMoney(booking.total);

    document.getElementById("serviceFee").value =
        booking.serviceFee || 0;

    updateCheckoutTotal();
}


/* =====================================
   15. XÁC NHẬN NHẬN PHÒNG
===================================== */

function checkInBooking() {
    if (!currentBooking) {
        alert("Vui lòng tìm phiếu đặt phòng trước!");
        return;
    }

    const bookings = getBookings();

    const index = bookings.findIndex(
        item => item.id === currentBooking.id
    );

    if (index === -1) {
        alert("Không tìm thấy dữ liệu đặt phòng!");
        return;
    }

    if (bookings[index].status !== "Chờ nhận phòng") {
        alert("Phiếu này không ở trạng thái chờ nhận phòng!");
        return;
    }

    const answer = confirm(
        "Bạn có chắc chắn muốn xác nhận nhận phòng?"
    );

    if (!answer) return;

    bookings[index].status = "Đang lưu trú";
    bookings[index].roomStatus = "Đang sử dụng";
    bookings[index].checkinTime = new Date().toLocaleString("vi-VN");

    saveBookings(bookings);

    currentBooking = bookings[index];

    displayCheckout(currentBooking);

    alert("Nhận phòng thành công!");
}


/* =====================================
   16. TÍNH TỔNG TIỀN TRẢ PHÒNG
===================================== */

function updateCheckoutTotal() {
    if (!currentBooking) return;

    const service = Number(
        document.getElementById("serviceFee").value
    ) || 0;

    const roomPrice = currentBooking.total;

    document.getElementById("outRoomPrice").textContent =
        formatMoney(roomPrice);

    document.getElementById("outService").textContent =
        formatMoney(service);

    document.getElementById("outTotal").textContent =
        formatMoney(roomPrice + service);
}


/* =====================================
   17. LÀM MỚI THÔNG TIN TRẢ PHÒNG
===================================== */

function clearCheckout() {
    currentBooking = null;

    document.getElementById("searchRoom").value = "";

    document.getElementById("outBookingId").textContent = "---";
    document.getElementById("outCustomer").textContent = "---";
    document.getElementById("outGuests").textContent = "---";
    document.getElementById("outRoom").textContent = "---";
    document.getElementById("outDate").textContent = "---";
    document.getElementById("outStatus").textContent = "---";

    document.getElementById("outRoomPrice").textContent = "0 VNĐ";
    document.getElementById("outService").textContent = "0 VNĐ";
    document.getElementById("outTotal").textContent = "0 VNĐ";

    document.getElementById("serviceFee").value = 0;
}


/* =====================================
   18. XÁC NHẬN TRẢ PHÒNG
===================================== */

function confirmCheckout() {
    if (!currentBooking) {
        alert("Vui lòng tìm phiếu đặt phòng trước!");
        return;
    }

    const bookings = getBookings();

    const index = bookings.findIndex(
        item => item.id === currentBooking.id
    );

    if (index === -1) {
        alert("Không tìm thấy dữ liệu đặt phòng!");
        return;
    }

    if (bookings[index].status !== "Đang lưu trú") {
        alert("Khách chưa nhận phòng nên không thể trả phòng!");
        return;
    }

    const service = Number(
        document.getElementById("serviceFee").value
    );

    if (!Number.isFinite(service) || service < 0) {
        alert("Chi phí dịch vụ không hợp lệ!");
        return;
    }

    const answer = confirm(
        "Bạn có chắc chắn muốn xác nhận trả phòng?"
    );

    if (!answer) return;

    bookings[index].status = "Hoàn tất";
    bookings[index].roomStatus = "Đang dọn dẹp";
    bookings[index].checkoutTime = new Date().toLocaleString("vi-VN");
    bookings[index].serviceFee = service;

    bookings[index].finalTotal =
        bookings[index].total + service;

    saveBookings(bookings);

    alert(
        "Trả phòng thành công!\n" +
        "Tổng thanh toán: " +
        formatMoney(bookings[index].finalTotal) +
        "\nTrạng thái phòng: Đang dọn dẹp"
    );

    clearCheckout();
}


/* =====================================
   19. KHỞI TẠO CHƯƠNG TRÌNH
===================================== */

updateBookingSummary();
renderBookingList();
