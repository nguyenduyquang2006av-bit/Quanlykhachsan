
// ======================================
// 1. KHAI BÁO GIÁ PHÒNG
// ======================================

const roomPrices = {
    P001: 1200000,
    P002: 1600000,
    P003: 3500000,
    P004: 1800000,
    P005: 2800000
};

let currentBooking = null;


// ======================================
// 2. LẤY DANH SÁCH ĐẶT PHÒNG
// ======================================

function getBookings() {
    return JSON.parse(localStorage.getItem("bookings")) || [];
}

function saveBookings(bookings) {
    localStorage.setItem("bookings", JSON.stringify(bookings));
}


// ======================================
// 3. CHUYỂN ĐỔI GIAO DIỆN
// ======================================

function showPage(page, event) {
    document.querySelectorAll(".page").forEach(item => {
        item.classList.remove("active-page");
    });

    document.querySelectorAll("nav a").forEach(item => {
        item.classList.remove("active");
    });

    if (page === "booking") {
        document.getElementById("booking").classList.add("active-page");
    } else {
        document.getElementById("checkoutPage").classList.add("active-page");
    }

    if (event) {
        event.preventDefault();
        event.currentTarget.classList.add("active");
    } else {
        document.querySelectorAll("nav a")[0].classList.toggle(
            "active", page === "booking"
        );
        document.querySelectorAll("nav a")[1].classList.toggle(
            "active", page === "checkout"
        );
    }
}


// ======================================
// 4. TÍNH SỐ ĐÊM VÀ TIỀN PHÒNG
// ======================================

function calculateDays() {
    const checkin = document.getElementById("checkin").value;
    const checkout = document.getElementById("checkout").value;

    if (!checkin || !checkout) {
        return 0;
    }

    const start = new Date(checkin + "T00:00:00");
    const end = new Date(checkout + "T00:00:00");

    const difference = end - start;

    return Math.ceil(difference / (1000 * 60 * 60 * 24));
}

function formatMoney(amount) {
    return amount.toLocaleString("vi-VN") + " VNĐ";
}


// ======================================
// 5. CẬP NHẬT TÓM TẮT ĐẶT PHÒNG
// ======================================

function updateBookingSummary() {
    const customer = document.getElementById("customer").value;
    const room = document.getElementById("room").value;

    const days = calculateDays();

    const price = roomPrices[room] || 0;
    const total = days > 0 ? days * price : 0;

    document.getElementById("sumCustomer").textContent =
        customer || "---";

    document.getElementById("sumRoom").textContent =
        room || "---";

    document.getElementById("sumDays").textContent =
        days > 0 ? days + " đêm" : "0 đêm";

    document.getElementById("sumPrice").textContent =
        formatMoney(total);
}

// Tự động cập nhật khi nhập dữ liệu

document.getElementById("customer").addEventListener(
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


// ======================================
// 6. LƯU ĐẶT PHÒNG
// ======================================

function saveBooking() {
    const customer = document.getElementById("customer").value.trim();
    const room = document.getElementById("room").value;
    const checkin = document.getElementById("checkin").value;
    const checkout = document.getElementById("checkout").value;

    const days = calculateDays();

    // Kiểm tra thông tin

    if (!customer || !room || !checkin || !checkout) {
        alert("Vui lòng nhập đầy đủ thông tin đặt phòng!");
        return;
    }

    if (days <= 0) {
        alert("Ngày trả phòng phải sau ngày nhận phòng!");
        return;
    }

    const bookings = getBookings();

    // Kiểm tra phòng đã được đặt chưa

    const roomBooked = bookings.some(item =>
        item.room === room && item.status === "Đang lưu trú"
    );

    if (roomBooked) {
        alert("Phòng này đã có lượt đặt chưa hoàn tất!");
        return;
    }

    const newBooking = {
        id: Date.now(),
        customer: customer,
        room: room,
        checkin: checkin,
        checkout: checkout,
        days: days,
        price: roomPrices[room],
        total: days * roomPrices[room],
        status: "Đang lưu trú"
    };

    bookings.push(newBooking);

    saveBookings(bookings);

    alert("Đặt phòng thành công!");

    resetBooking();
}


// ======================================
// 7. HỦY THÔNG TIN ĐẶT PHÒNG
// ======================================

function resetBooking() {
    document.getElementById("customer").value = "";
    document.getElementById("room").value = "";
    document.getElementById("checkin").value = "";
    document.getElementById("checkout").value = "";

    updateBookingSummary();
}


// ======================================
// 8. TÌM KIẾM PHÒNG
// ======================================

function searchBooking() {
    const room = document.getElementById("searchRoom")
        .value.trim().toUpperCase();

    if (!room) {
        alert("Vui lòng nhập mã phòng!");
        return;
    }

    const bookings = getBookings();

    // Tìm lượt lưu trú chưa hoàn tất

    const booking = bookings.find(item =>
        item.room === room && item.status === "Đang lưu trú"
    );

    if (!booking) {
        alert("Không tìm thấy lượt lưu trú của phòng này!");
        currentBooking = null;
        clearCheckout();
        return;
    }

    currentBooking = booking;

    displayCheckout(booking);
}


// ======================================
// 9. HIỂN THỊ THÔNG TIN TRẢ PHÒNG
// ======================================

function displayCheckout(booking) {
    document.getElementById("outCustomer").textContent =
        booking.customer;

    document.getElementById("outRoom").textContent =
        booking.room;

    document.getElementById("outDate").textContent =
        booking.checkin + " / " + booking.checkout;

    document.getElementById("outRoomPrice").textContent =
        formatMoney(booking.total);

    document.getElementById("serviceFee").value = 0;

    updateCheckoutTotal();
}


// ======================================
// 10. TÍNH TỔNG THANH TOÁN
// ======================================

function updateCheckoutTotal() {
    if (!currentBooking) {
        return;
    }

    const service = Number(
        document.getElementById("serviceFee").value
    ) || 0;

    const roomPrice = currentBooking.total;

    const total = roomPrice + service;

    document.getElementById("outRoomPrice").textContent =
        formatMoney(roomPrice);

    document.getElementById("outService").textContent =
        formatMoney(service);

    document.getElementById("outTotal").textContent =
        formatMoney(total);
}


// ======================================
// 11. XÓA THÔNG TIN TRẢ PHÒNG
// ======================================

function clearCheckout() {
    currentBooking = null;

    document.getElementById("outCustomer").textContent = "---";
    document.getElementById("outRoom").textContent = "---";
    document.getElementById("outDate").textContent = "---";

    document.getElementById("outRoomPrice").textContent = "0 VNĐ";
    document.getElementById("outService").textContent = "0 VNĐ";
    document.getElementById("outTotal").textContent = "0 VNĐ";

    document.getElementById("serviceFee").value = 0;
}


// ======================================
// 12. XÁC NHẬN TRẢ PHÒNG
// ======================================

function confirmCheckout() {
    if (!currentBooking) {
        alert("Vui lòng tìm kiếm phòng trước!");
        return;
    }

    const confirm = window.confirm(
        "Bạn có chắc chắn muốn xác nhận trả phòng?"
    );

    if (!confirm) {
        return;
    }

    const bookings = getBookings();

    // Cập nhật trạng thái lượt lưu trú

    const index = bookings.findIndex(item =>
        item.id === currentBooking.id
    );

    if (index === -1) {
        alert("Không tìm thấy dữ liệu đặt phòng!");
        return;
    }

    const service = Number(
        document.getElementById("serviceFee").value
    ) || 0;

    if (service < 0) {
        alert("Chi phí dịch vụ không hợp lệ!");
        return;
    }

    bookings[index].status = "Đã trả phòng";
    bookings[index].serviceFee = service;
    bookings[index].finalTotal =
        bookings[index].total + service;

    saveBookings(bookings);

    alert(
        "Trả phòng thành công!\nTổng thanh toán: " +
        formatMoney(bookings[index].finalTotal)
    );

    clearCheckout();

    document.getElementById("searchRoom").value = "";
}
