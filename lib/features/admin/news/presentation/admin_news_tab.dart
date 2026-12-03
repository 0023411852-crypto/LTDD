import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/app_confirmation_dialog.dart';
import '../../../../models/article.dart';
import '../controllers/admin_news_controller.dart';

class AdminNewsTab extends StatelessWidget {
  final AdminNewsController controller;
  final Color surfaceColor;
  final Color textColor;
  final Color subTextColor;
  final Color borderColor;
  final Color chipColor;
  final Color inputFillColor;

  const AdminNewsTab({
    super.key,
    required this.controller,
    required this.surfaceColor,
    required this.textColor,
    required this.subTextColor,
    required this.borderColor,
    required this.chipColor,
    required this.inputFillColor,
  });

  @override
  Widget build(BuildContext context) {
    final filtered = controller.getFilteredArticles();
    final allArticles = controller.allArticles;
    final pendingTitles = controller.pendingTitles;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // Search & Filter header
          Container(
            color: surfaceColor,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                TextField(
                  onChanged: (val) => controller.setSearchQuery(val),
                  decoration: InputDecoration(
                    hintText:
                        'Tìm kiếm trên ${allArticles.length} bài viết thật...',
                    hintStyle:
                        TextStyle(color: Colors.grey.shade400, fontSize: 13.5),
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: Color(0xFF1E60F2), size: 22),
                    suffixIcon: controller.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () => controller.setSearchQuery(''),
                          )
                        : null,
                    filled: true,
                    fillColor: inputFillColor,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: borderColor),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Filter tabs
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: ['Tất cả', 'Tin nóng tự động', 'Tin tự đăng', 'Đã duyệt', 'Chờ duyệt'].map((tab) {
                      final isSel = controller.filter == tab;
                      final count = tab == 'Tất cả'
                          ? allArticles.length
                          : tab == 'Tin nóng tự động'
                              ? controller.hotArticles.length
                              : tab == 'Tin tự đăng'
                                  ? controller.selfAuthoredCount
                                  : tab == 'Chờ duyệt'
                              ? pendingTitles.length
                              : allArticles.length - pendingTitles.length;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text('$tab ($count)'),
                          selected: isSel,
                          onSelected: (_) => controller.setFilter(tab),
                          selectedColor:
                              const Color(0xFF1E60F2).withOpacity(0.12),
                          checkmarkColor: const Color(0xFF1E60F2),
                          labelStyle: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                isSel ? FontWeight.w700 : FontWeight.w500,
                            color:
                                isSel ? const Color(0xFF1E60F2) : subTextColor,
                          ),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // News list
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.article_outlined,
                            size: 54, color: Color(0xFFCBD5E1)),
                        const SizedBox(height: 12),
                        Text(
                          allArticles.isEmpty
                              ? 'Đang tải dữ liệu từ RSS...'
                              : 'Không tìm thấy bài viết nào phù hợp',
                          style: TextStyle(color: subTextColor),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final article = filtered[index];
                      final isPending = pendingTitles.contains(article.title);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Thumbnail
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: 80,
                                height: 74,
                                color: borderColor,
                                child: article.imageUrl != null
                                    ? CachedNetworkImage(
                                        imageUrl: article.imageUrl!,
                                        memCacheWidth: 240,
                                        fit: BoxFit.cover,
                                        placeholder: (_, __) => const Center(
                                          child: SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2),
                                          ),
                                        ),
                                        errorWidget: (_, __, ___) => const Icon(
                                          Icons.image_not_supported_outlined,
                                          color: Color(0xFF94A3B8),
                                          size: 28,
                                        ),
                                      )
                                    : const Icon(Icons.newspaper_rounded,
                                        color: Color(0xFF1E60F2), size: 30),
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Content
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    article.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: textColor,
                                      height: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: chipColor,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          article.source,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF1E60F2),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        article.publishedAt != null
                                            ? '${article.publishedAt!.day}/${article.publishedAt!.month}'
                                            : 'Gần đây',
                                        style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF94A3B8)),
                                      ),
                                      Builder(
                                        builder: (_) {
                                          DateTime? effectiveExpiresAt = article.expiresAt;
                                          if (effectiveExpiresAt == null) {
                                            for (final c in controller.categories) {
                                              if (c.label.trim().toLowerCase() == article.category.trim().toLowerCase() ||
                                                  c.source.trim().toLowerCase() == article.source.trim().toLowerCase()) {
                                                if (c.retentionDays > 0) {
                                                  final baseDate = article.publishedAt ?? DateTime.now();
                                                  effectiveExpiresAt = baseDate.add(Duration(days: c.retentionDays));
                                                }
                                                break;
                                              }
                                            }
                                          }

                                          if (effectiveExpiresAt != null) {
                                            return Padding(
                                              padding: const EdgeInsets.only(left: 6),
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFF59E0B).withOpacity(0.12),
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  'Hết hạn: ${effectiveExpiresAt.day}/${effectiveExpiresAt.month}',
                                                  style: const TextStyle(
                                                    fontSize: 10,
                                                    color: Color(0xFFD97706),
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            );
                                          } else {
                                            return Padding(
                                              padding: const EdgeInsets.only(left: 6),
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF10B981).withOpacity(0.12),
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: const Text(
                                                  'Lưu vĩnh viễn',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    color: Color(0xFF10B981),
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Actions
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                // Toggle status
                                InkWell(
                                  onTap: () {
                                    controller.toggleApproval(article.title);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(isPending
                                            ? 'Đã duyệt bài viết "${article.title}"'
                                            : 'Đã chuyển bài viết sang Chờ duyệt'),
                                        backgroundColor: isPending
                                            ? Colors.green
                                            : Colors.orange,
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: !isPending
                                          ? const Color(0xFFECFDF5)
                                          : const Color(0xFFFFFBEB),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: !isPending
                                            ? const Color(0xFF10B981)
                                                .withOpacity(0.3)
                                            : const Color(0xFFF59E0B)
                                                .withOpacity(0.3),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          !isPending
                                              ? Icons.check_circle_rounded
                                              : Icons.hourglass_top_rounded,
                                          size: 13,
                                          color: !isPending
                                              ? const Color(0xFF059669)
                                              : const Color(0xFFD97706),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          !isPending ? 'Đã duyệt' : 'Chờ duyệt',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                            color: !isPending
                                                ? const Color(0xFF059669)
                                                : const Color(0xFFD97706),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),

                                // Edit article (chỉ bài Admin tự đăng)
                                if (article.id != null && article.id!.isNotEmpty) ...[
                                  InkWell(
                                    onTap: () => showAddArticleDialog(context, editing: article),
                                    borderRadius: BorderRadius.circular(6),
                                    child: const Padding(
                                      padding: EdgeInsets.all(4),
                                      child: Icon(Icons.edit_rounded,
                                          color: Color(0xFF1E60F2), size: 19),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                ],

                                // Delete article
                                InkWell(
                                  onTap: () async {
                                    final confirmed = await showAppConfirmationDialog(
                                      context: context,
                                      type: AppConfirmationType.danger,
                                      icon: Icons.delete_outline_rounded,
                                      title: 'Xác nhận xóa bài viết?',
                                      description:
                                          'Bài viết "${article.title}" sẽ bị xóa vĩnh viễn khỏi danh sách bài viết.',
                                      confirmText: 'Xóa bài viết',
                                      cancelText: 'Hủy bỏ',
                                    );
                                    if (confirmed == true && context.mounted) {
                                      await controller.deleteArticlePermanently(article.title);
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: const Row(
                                            children: [
                                              Icon(Icons.check_circle_rounded,
                                                  color: Colors.white, size: 20),
                                              SizedBox(width: 8),
                                              Expanded(
                                                child: Text('Đã xóa bài viết khỏi ứng dụng'),
                                              ),
                                            ],
                                          ),
                                          backgroundColor: const Color(0xFFEF4444),
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(6),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(Icons.delete_outline_rounded,
                                        color: Color(0xFFEF4444), size: 19),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF1654F0),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Đăng tin mới',
            style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
        onPressed: () => showAddArticleDialog(context),
      ),
    );
  }

  void showAddArticleDialog(BuildContext context, {Article? editing}) {
    final isEditing = editing != null;
    final titleCtrl = TextEditingController(text: editing?.title ?? '');
    final subtitleCtrl = TextEditingController();
    final descCtrl = TextEditingController(text: editing?.description ?? '');
    final authorCtrl =
        TextEditingController(text: editing?.source ?? 'Ban Biên Tập');
    final tagsCtrl = TextEditingController(text: editing?.tags.join(', ') ?? '');
    final inlineImagesCtrl =
        TextEditingController(text: editing?.inlineImageUrls.join(', ') ?? '');
    final imageUrlCtrl = TextEditingController(text: editing?.imageUrl ?? '');
    int selectedRetentionDays = 0; // 0 = Giữ vĩnh viễn không xóa
    bool retentionTouched = false; // khi sửa bài: không đụng thì giữ nguyên hạn cũ
    if (editing?.expiresAt != null) {
      final left = editing!.expiresAt!.difference(DateTime.now()).inDays;
      selectedRetentionDays =
          left <= 1 ? 1 : (left <= 3 ? 3 : (left <= 7 ? 7 : 30));
    }
    String selectedCatLabel =
        (editing != null && editing.category.isNotEmpty) ? editing.category : 'Thời sự';
    final catOptions = [
      'Thời sự',
      'Công nghệ',
      'Kinh tế',
      'Thể thao',
      'Thế giới',
      'Giải trí',
      'Sức khỏe'
    ];
    if (!catOptions.contains(selectedCatLabel)) catOptions.add(selectedCatLabel);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx2).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1654F0).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.post_add_rounded,
                              color: Color(0xFF1654F0), size: 20),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          isEditing ? 'Sửa bài viết' : 'Đăng bài viết mới',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: textColor),
                        ),
                      ],
                    ),
                    IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(ctx2)),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Bài viết sẽ hiển thị ngay trên toàn bộ ứng dụng',
                    style: TextStyle(fontSize: 12, color: subTextColor)),
                const Divider(height: 20),

                // Tiêu đề
                _buildDialogLabel('Tiêu đề bài viết', isRequired: true),
                const SizedBox(height: 6),
                TextField(
                  controller: titleCtrl,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600),
                  decoration: _dialogInputDeco(
                      'Nhập tiêu đề tin tức nổi bật...', Icons.title_rounded),
                ),
                const SizedBox(height: 12),

                // Phụ đề
                _buildDialogLabel('Phụ đề / Dòng mô tả ngắn'),
                const SizedBox(height: 6),
                TextField(
                  controller: subtitleCtrl,
                  decoration: _dialogInputDeco(
                      'Dòng mô tả phụ bên dưới tiêu đề...',
                      Icons.short_text_rounded),
                ),
                const SizedBox(height: 12),

                // Danh mục
                _buildDialogLabel('Danh mục / Chuyên mục'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: catOptions.map((cat) {
                    final isSel = selectedCatLabel == cat;
                    return GestureDetector(
                      onTap: () => setModalState(() => selectedCatLabel = cat),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSel ? const Color(0xFF1654F0) : chipColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: isSel
                                  ? const Color(0xFF1654F0)
                                  : borderColor),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: isSel ? Colors.white : subTextColor,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                // Tags
                _buildDialogLabel('Tags / Từ khóa'),
                const SizedBox(height: 6),
                TextField(
                  controller: tagsCtrl,
                  decoration: _dialogInputDeco(
                    'Ví dụ: công nghệ, AI, Việt Nam (cách nhau bằng dấu phẩy)',
                    Icons.sell_outlined,
                  ),
                ),
                const SizedBox(height: 12),

                // URL / Chọn ảnh
                _buildDialogLabel('Hình ảnh đại diện bài viết (Thumbnail)'),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: imageUrlCtrl,
                        keyboardType: TextInputType.url,
                        decoration: _dialogInputDeco(
                          'Dán URL ảnh hoặc chọn từ máy...',
                          Icons.image_rounded,
                        ),
                        onChanged: (_) => setModalState(() {}),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: () => _showImageSourcePicker(context, imageUrlCtrl, setModalState),
                      icon: const Icon(Icons.add_a_photo_rounded, size: 18),
                      label: const Text('Chọn ảnh'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF1654F0),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
                if (imageUrlCtrl.text.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: imageUrlCtrl.text.trim().startsWith('data:image')
                            ? Image.memory(
                                base64Decode(imageUrlCtrl.text.trim().split(',').last),
                                height: 150,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _buildImageErrorBox(),
                              )
                            : Image.network(
                                imageUrlCtrl.text.trim(),
                                height: 150,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _buildImageErrorBox(),
                              ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () {
                            setModalState(() {
                              imageUrlCtrl.clear();
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.65),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close_rounded, color: Colors.white, size: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),

                // Nội dung bài viết chi tiết
                _buildDialogLabel('Nội dung bài viết (Tự sáng tác / Chi tiết)', isRequired: true),
                const SizedBox(height: 6),
                TextField(
                  controller: descCtrl,
                  maxLines: 6,
                  decoration: _dialogInputDeco(
                      'Viết toàn bộ nội dung bài báo, tin tức độc quyền hoặc phân tích chi tiết tại đây...',
                      Icons.notes_rounded),
                ),
                const SizedBox(height: 12),

                // Nguồn / Tác giả
                _buildDialogLabel('Tác giả / Nguồn tin'),
                const SizedBox(height: 6),
                TextField(
                  controller: authorCtrl,
                  decoration: _dialogInputDeco(
                      'Tên tác giả, Ban Biên Tập, Tin Tức 24h...', Icons.person_rounded),
                ),
                const SizedBox(height: 12),

                // Thời gian lưu trữ bài viết của Admin
                _buildDialogLabel('Thời gian lưu trữ bài viết'),
                const SizedBox(height: 4),
                Text(
                  'Admin có toàn quyền chọn giữ lại vĩnh viễn hoặc tự động hết hạn sau khoảng thời gian quy định',
                  style: TextStyle(fontSize: 11.5, color: subTextColor),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    (0, 'Giữ vĩnh viễn (Không xóa)'),
                    (1, 'Hết hạn sau 1 ngày'),
                    (3, 'Hết hạn sau 3 ngày'),
                    (7, 'Hết hạn sau 7 ngày'),
                    (30, 'Hết hạn sau 30 ngày'),
                  ].map((item) {
                    final isSel = selectedRetentionDays == item.$1;
                    return ChoiceChip(
                      label: Text(item.$2),
                      selected: isSel,
                      selectedColor: const Color(0xFF10B981),
                      labelStyle: TextStyle(
                        color: isSel ? Colors.white : textColor,
                        fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 12,
                      ),
                      onSelected: (_) {
                        setModalState(() {
                          selectedRetentionDays = item.$1;
                          retentionTouched = true;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // Nút đăng
                ElevatedButton.icon(
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Vui lòng nhập tiêu đề bài viết'),
                            backgroundColor: Colors.red),
                      );
                      return;
                    }

                    final newTitle = titleCtrl.text.trim();
                    final newDesc = [
                      if (subtitleCtrl.text.trim().isNotEmpty)
                        subtitleCtrl.text.trim(),
                      if (descCtrl.text.trim().isNotEmpty) descCtrl.text.trim(),
                    ].join('\n\n').isNotEmpty
                        ? [
                            if (subtitleCtrl.text.trim().isNotEmpty)
                              subtitleCtrl.text.trim(),
                            if (descCtrl.text.trim().isNotEmpty)
                              descCtrl.text.trim(),
                          ].join('\n\n')
                        : newTitle;
                    final newAuthor = authorCtrl.text.trim().isEmpty
                        ? 'Admin / $selectedCatLabel'
                        : authorCtrl.text.trim();
                    final tags = tagsCtrl.text
                        .split(',')
                        .map((tag) => tag.trim())
                        .where((tag) => tag.isNotEmpty)
                        .toSet()
                        .toList();
                    final inlineImageUrls = inlineImagesCtrl.text
                        .split(',')
                        .map((url) => url.trim())
                        .where((url) => url.startsWith('http'))
                        .toSet()
                        .toList();
                    final imgUrl = imageUrlCtrl.text.trim().isNotEmpty
                        ? imageUrlCtrl.text.trim()
                        : null;
                    final link = editing?.link ??
                        'internal://article_${DateTime.now().millisecondsSinceEpoch}';

                    final DateTime? expiresAt = (isEditing && !retentionTouched)
                        ? editing.expiresAt
                        : (selectedRetentionDays > 0
                            ? DateTime.now().add(Duration(days: selectedRetentionDays))
                            : null);

                    try {
                      final article = Article(
                        id: editing?.id,
                        title: newTitle,
                        link: link,
                        description: newDesc,
                        imageUrl: imgUrl,
                        source: newAuthor,
                        publishedAt: editing?.publishedAt ?? DateTime.now(),
                        expiresAt: expiresAt,
                        category: selectedCatLabel,
                        tags: tags,
                        inlineImageUrls: inlineImageUrls,
                      );
                      if (isEditing) {
                        await controller.updateArticle(article, oldTitle: editing.title);
                      } else {
                        await controller.addNewArticle(article);
                      }
                    } catch (error) {
                      if (!ctx2.mounted) return;
                      ScaffoldMessenger.of(ctx2).showSnackBar(
                        SnackBar(
                          content: Text('Không thể lưu bài viết: $error'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    Navigator.pop(ctx2);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.check_circle_rounded,
                                color: Colors.white, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Text(
                                    isEditing
                                        ? 'Đã lưu thay đổi bài "$newTitle"'
                                        : 'Đã đăng bài "$newTitle" thành công!')),
                          ],
                        ),
                        backgroundColor: const Color(0xFF10B981),
                      ),
                    );
                  },
                  icon: const Icon(Icons.send_rounded, color: Colors.white),
                  label: Text(isEditing ? 'Lưu thay đổi' : 'Đăng bài viết ngay',
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1654F0),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDialogLabel(String text, {bool isRequired = false}) {
    return Row(
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        if (isRequired)
          const Text(' *',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
      ],
    );
  }

  InputDecoration _dialogInputDeco(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF1654F0), size: 18),
      filled: true,
      fillColor: inputFillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
    );
  }

  Widget _buildImageErrorBox() {
    return Container(
      height: 140,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.broken_image_rounded, color: Colors.grey),
            SizedBox(width: 8),
            Text(
              'Không thể xem trước ảnh. Vui lòng kiểm tra lại đường dẫn.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  void _showImageSourcePicker(
    BuildContext context,
    TextEditingController controller,
    StateSetter setModalState,
  ) {
    final sampleImages = [
      {
        'title': 'Thời sự & Xã hội',
        'url': 'https://images.unsplash.com/photo-1504711434969-e33886168f5c?q=80&w=800',
        'icon': '📰',
      },
      {
        'title': 'Công nghệ & AI',
        'url': 'https://images.unsplash.com/photo-1518770660439-4636190af475?q=80&w=800',
        'icon': '💻',
      },
      {
        'title': 'Thời tiết & Dự báo',
        'url': 'https://images.unsplash.com/photo-1516912481808-3406841bd33c?q=80&w=800',
        'icon': '🌦️',
      },
      {
        'title': 'Thể thao & Bóng đá',
        'url': 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?q=80&w=800',
        'icon': '⚽',
      },
      {
        'title': 'Kinh doanh & Thị trường',
        'url': 'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?q=80&w=800',
        'icon': '📈',
      },
      {
        'title': 'Giải trí & Nghệ thuật',
        'url': 'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?q=80&w=800',
        'icon': '🎬',
      },
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.photo_library_rounded, color: Color(0xFF1654F0)),
                  const SizedBox(width: 10),
                  const Text(
                    'Chọn ảnh bài viết',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Chọn mẫu hình ảnh chất lượng cao theo chuyên mục:',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.grey),
              ),
              const SizedBox(height: 10),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: sampleImages.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (context, i) {
                    final item = sampleImages[i];
                    return ListTile(
                      leading: Text(item['icon']!, style: const TextStyle(fontSize: 24)),
                      title: Text(item['title']!, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      trailing: const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF1654F0), size: 20),
                      onTap: () {
                        setModalState(() {
                          controller.text = item['url']!;
                        });
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
