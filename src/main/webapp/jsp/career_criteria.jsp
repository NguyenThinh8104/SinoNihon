<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Tiêu chí nghề nghiệp</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --card-bg: #ffffff;
            --text-main: #1f2937;
            --text-sub: #6b7280;
            --primary: #4338ca;
            --primary-soft: #e0e7ff;
            --border: #e5e7eb;
            --radius-lg: 16px;
            --radius-md: 10px;
        }

        * { box-sizing: border-box; }

        body {
            font-family: 'Inter', sans-serif;
            margin: 0;
            padding: 24px;
            background: #ffffff;
            color: var(--text-main);
        }

        .page { max-width: 1050px; margin: 0 auto; }

        .heading { margin-bottom: 25px; border-bottom: 1px solid var(--border); padding-bottom: 15px;}
        .heading h2 { margin: 0 0 8px; font-size: 24px; color: #111827; }
        .subtitle { color: var(--text-sub); margin: 0; font-size: 14px; }

        .industry-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
            gap: 12px;
            margin-bottom: 25px;
        }

        .industry-btn {
            border: 1px solid var(--border);
            background: var(--card-bg);
            border-radius: var(--radius-md);
            padding: 14px 16px;
            font-size: 14px;
            font-weight: 600;
            text-align: center;
            cursor: pointer;
            color: #4b5563;
            transition: all 0.2s ease;
        }

        .industry-btn:hover { border-color: #c7d2fe; background: #f9fafb; color: var(--primary);}

        .industry-btn.active {
            background: var(--primary);
            color: #ffffff;
            border-color: var(--primary);
            box-shadow: 0 4px 10px rgba(67, 56, 202, 0.2);
        }

        .detail-card {
            background: var(--card-bg);
            border-radius: var(--radius-lg);
            padding: 25px;
            border: 1px solid var(--border);
            box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05);
        }

        .detail-card h3 {
            margin: 0 0 20px;
            color: var(--primary);
            font-size: 20px;
            background: var(--primary-soft);
            display: inline-block;
            border-radius: 8px;
            padding: 8px 16px;
        }

        .section-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 20px; }

        .detail-section { background: #f9fafb; border: 1px solid #f3f4f6; border-radius: 12px; padding: 20px; }
        .detail-section .section-title {
            display: inline-block; margin-bottom: 12px; padding: 4px 12px; border-radius: 20px;
            background: #ffffff; border: 1px solid #e5e7eb; color: #111827; font-weight: 600; font-size: 13px; text-transform: uppercase;
        }

        .detail-section ul { margin: 0; padding-left: 20px; line-height: 1.6; color: #374151; font-size: 14px; }
        .detail-section li + li { margin-top: 10px; }

        @media (max-width: 768px) { .section-grid { grid-template-columns: 1fr; } }
    </style>
</head>
<body>
<div class="page">
    <div class="heading">
        <h2>Tiêu chí nghề nghiệp</h2>
        <p class="subtitle">Chọn một ngành nghề để tìm hiểu về yêu cầu và kỹ năng ứng tuyển.</p>
    </div>

    <div class="industry-grid" id="industryGrid"></div>

    <div class="detail-card">
        <h3 id="industryTitle">Khu công nghiệp</h3>
        <div class="section-grid">
            <div class="detail-section"><span class="section-title">Yêu cầu</span><ul id="requirementsList"></ul></div>
            <div class="detail-section"><span class="section-title">Kỹ năng ứng dụng</span><ul id="skillsList"></ul></div>
            <div class="detail-section"><span class="section-title">Ghi chú</span><ul id="notesList"></ul></div>
        </div>
    </div>
</div>

<script>
    // Dữ liệu JSON giữ nguyên hoàn toàn
    const industries = [
        {
            id: "industrial_park", name: "Khu công nghiệp",
            requirements: [
                "Học để dùng, không phải học để thi: doanh nghiệp trong KCN cần nhân sự giao tiếp để ra kết quả, không chỉ cần bằng cấp đẹp.",
                "Khối Sản xuất là tiền tuyến: cần phiên dịch hiện trường, quản lý sản xuất, kỹ sư (Điện, Cơ khí, QC/QA) để vận hành máy móc và kiểm soát chất lượng.",
                "Khối Văn phòng cần khả năng xử lý chứng từ, hợp đồng và luật định ở các vị trí Hành chính nhân sự, Thu mua, Xuất nhập khẩu, Kế toán.",
                "Khối Kinh doanh cần sự khéo léo trong đàm phán và tác phong chuyên nghiệp cho Trợ lý giám đốc, Sales/Sales Admin.",
                "Nhà tuyển dụng ưu tiên năng lực ứng dụng thực tế: đọc hiểu email doanh nghiệp, báo cáo chuyên sâu và truyền đạt mệnh lệnh chính xác."
            ],
            skills: [
                "Với nhóm quản lý và trợ lý: đọc hiểu email/báo cáo doanh nghiệp và truyền đạt chỉ đạo từ cấp trên xuống dưới một cách chuẩn xác.",
                "Với nhóm kỹ thuật và văn phòng: giao tiếp trực tiếp với sếp, giải thích vấn đề phát sinh trên dây chuyền và báo cáo công việc mạch lạc.",
                "Kiến thức nền công nghiệp: nắm 5S, Kaizen, tiêu chuẩn chất lượng ISO và quy trình Incoterms trong xuất nhập khẩu.",
                "Phản xạ hiện trường: chuyển ngữ linh hoạt giữa thuật ngữ máy móc khô khan và ngôn ngữ bình dân của công nhân.",
                "Nhạy bén xử lý từ ngữ địa phương/tiếng lóng thường gặp trong xưởng sản xuất.",
                "Tác phong văn hóa: công ty Nhật cần chuẩn Ho-ren-so (Báo cáo - Liên lạc - Thảo luận), công ty Trung ưu tiên tốc độ, linh hoạt và đàm phán quyết liệt."
            ],
            notes: [
                "Giá trị thực tế: dùng ngoại ngữ như công cụ làm việc giúp mức lương cao hơn từ 10% - 40% so với nhân sự thuần chuyên môn.",
                "Mức khởi điểm phổ biến cho sinh viên mới ra trường: khoảng 10 - 15 triệu VNĐ.",
                "Sau 1 - 3 năm kinh nghiệm thực chiến, mức lương thường tăng lên khoảng 15 - 25 triệu VNĐ.",
                "Nhân sự thích nghi tốt có cơ hội được tập đoàn lớn như Panasonic, Samsung cử đi đào tạo ngắn hạn tại Nhật Bản hoặc Trung Quốc.",
                "Lời khuyên CV thực chiến: làm nổi bật thuật ngữ chuyên ngành đã nắm vững (Logistics, QC, Sản xuất), tình huống thực tế đã xử lý bằng ngoại ngữ và kết quả mang lại.",
                "Trình bày CV tối giản, trang trọng, tập trung vào giá trị công việc bạn có thể tạo ra cho nhà máy ngay từ ngày đầu."
            ]
        },
        {
            id: "logistics", name: "Hậu cần (Logistics)",
            requirements: ["Nắm được luồng hàng tồn kho, vận hành kho và quy trình giao nhận.", "Có khả năng đọc hiểu chứng từ vận chuyển và nhãn hàng hóa cơ bản.", "Có kỹ năng máy tính cơ bản để sử dụng các hệ thống quản lý."],
            skills: ["Đảm bảo độ chính xác dữ liệu và chú ý đến chi tiết.", "Giao tiếp hiệu quả với nhà cung cấp, tài xế và đội ngũ kho.", "Xử lý tình huống khi đơn hàng bị chậm hoặc sai thông tin giao nhận."],
            notes: ["Nên nhấn mạnh khả năng quản lý thời gian và làm nhiều việc cùng lúc.", "Ưu tiên nêu kinh nghiệm với Excel hoặc phần mềm logistics."]
        },
        {
            id: "it", name: "Công nghệ thông tin",
            requirements: ["Có nền tảng vững về lập trình và nguyên lý phát triển phần mềm.", "Hiểu về quản lý phiên bản mã nguồn, kiểm thử và gỡ lỗi.", "Có khả năng đọc tài liệu kỹ thuật bằng tiếng Anh/tiếng Nhật."],
            skills: ["Tư duy phân rã bài toán và giải quyết vấn đề theo hướng thuật toán.", "Trình bày dự án Portfolio/GitHub rõ ràng trong phỏng vấn.", "Giao tiếp và phối hợp nhóm hiệu quả trong môi trường Agile."],
            notes: ["Nên chuẩn bị ít nhất 1-2 dự án có giá trị ứng dụng rõ ràng.", "Luyện cách giải thích quyết định kỹ thuật ngắn gọn, dễ hiểu."]
        },
        {
            id: "hotel_management", name: "Quản trị khách sạn",
            requirements: [
                "Cẩn thận, tỉ mỉ, chỉn chu trong mọi khâu: đón tiếp khách, đặt phòng, phục vụ ăn uống, thanh toán và vệ sinh buồng phòng.",
                "Mọi công việc đều cần độ chính xác cao vì chỉ một sai sót nhỏ cũng có thể ảnh hưởng trực tiếp đến trải nghiệm khách hàng.",
                "Khả năng giao tiếp ngoại ngữ tốt là yêu cầu nổi bật để giao tiếp hiệu quả, hiểu nhu cầu, tư vấn phù hợp và xử lý tình huống chuyên nghiệp.",
                "Tự tin, năng động, ứng xử linh hoạt để thích nghi với môi trường khách sạn hiện đại, nhanh và nhiều áp lực.",
                "Chịu được áp lực công việc lớn, làm việc theo ca (kể cả tối, cuối tuần, lễ Tết) và luôn giữ thái độ bình tĩnh, chuyên nghiệp.",
                "Có khả năng tổ chức, sắp xếp công việc và phối hợp nhịp nhàng giữa các bộ phận: lễ tân, buồng phòng, nhà bếp, phục vụ, chăm sóc khách hàng.",
                "Am hiểu văn hóa - xã hội để ứng xử tinh tế với khách từ nhiều quốc gia khác nhau."
            ],
            skills: [
                "Học tiếng Trung/tiếng Nhật giúp tạo lợi thế nghề nghiệp rõ rệt trong ngành Quản trị khách sạn.",
                "Tiếng Trung phù hợp khi làm tại khách sạn có lượng khách Trung Quốc đông, doanh nghiệp lữ hành phục vụ khách Trung, nhà hàng/resort/trung tâm dịch vụ quốc tế hoặc môi trường hợp tác với đối tác Trung Quốc, Đài Loan, Hồng Kông.",
                "Ứng dụng tiếng Trung vào các nghiệp vụ thực tế: check-in/check-out, hướng dẫn dịch vụ, tiếp nhận đặt phòng/đặt bàn, giải đáp thắc mắc, xử lý tình huống phát sinh.",
                "Tiếng Nhật phù hợp với khách sạn cao cấp, môi trường chuyên nghiệp, doanh nghiệp Nhật trong lĩnh vực khách sạn - du lịch - dịch vụ.",
                "Ứng dụng tiếng Nhật để đáp ứng phong cách phục vụ chuẩn chỉnh, kỷ luật, tinh tế; giao tiếp lịch sự và đúng giờ theo kỳ vọng của khách Nhật."
            ],
            notes: [
                "Yêu cầu bổ sung nhà tuyển dụng thường quan tâm: kiến thức chuyên môn tốt về vận hành khách sạn, lễ tân, buồng phòng, nhà hàng, chăm sóc khách hàng và quản lý dịch vụ.",
                "Ngoại hình cân đối, tác phong chuyên nghiệp giúp tạo thiện cảm tốt với khách hàng ngay từ lần gặp đầu tiên.",
                "Sức khỏe tốt là điều kiện cần vì công việc có cường độ cao, phải đứng nhiều, di chuyển nhiều và làm theo ca.",
                "Ăn mặc gọn gàng, lịch sự thể hiện mức độ chuyên nghiệp trong môi trường dịch vụ.",
                "Khả năng ứng xử tốt rất quan trọng: biết lắng nghe, thấu hiểu tâm lý khách hàng, xử lý khéo léo tình huống bất ngờ và luôn giữ thái độ lịch sự."
            ]
        }
    ];

    const industryGrid = document.getElementById("industryGrid");
    const industryTitle = document.getElementById("industryTitle");
    const requirementsList = document.getElementById("requirementsList");
    const skillsList = document.getElementById("skillsList");
    const notesList = document.getElementById("notesList");

    function renderList(target, data) {
        target.innerHTML = "";
        data.forEach(item => {
            const li = document.createElement("li");
            li.textContent = item;
            target.appendChild(li);
        });
    }

    function setActiveIndustry(industryId) {
        const selected = industries.find(item => item.id === industryId) || industries[0];
        industryTitle.textContent = selected.name;
        renderList(requirementsList, selected.requirements);
        renderList(skillsList, selected.skills);
        renderList(notesList, selected.notes);
        document.querySelectorAll(".industry-btn").forEach(btn => {
            btn.classList.toggle("active", btn.dataset.industryId === selected.id);
        });
    }

    function initIndustryButtons() {
        industries.forEach(industry => {
            const button = document.createElement("button");
            button.type = "button";
            button.className = "industry-btn";
            button.dataset.industryId = industry.id;
            button.textContent = industry.name;
            button.addEventListener("click", () => setActiveIndustry(industry.id));
            industryGrid.appendChild(button);
        });
    }

    initIndustryButtons();
    setActiveIndustry(industries[0].id);
</script>

</body>
</html>