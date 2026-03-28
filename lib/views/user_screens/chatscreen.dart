import 'package:flutter/material.dart';
import 'package:jms/helper/style.dart' as style;
import 'package:jms/view_models/chat_view_model.dart';
import 'package:provider/provider.dart';

class ChatScreenWithBadge extends StatefulWidget {
  final int customerId;
  final String referralCode;

  const ChatScreenWithBadge({
    super.key,
    required this.customerId,
    required this.referralCode,
  });

  @override
  State<ChatScreenWithBadge> createState() => _ChatScreenWithBadgeState();
}

class _ChatScreenWithBadgeState extends State<ChatScreenWithBadge> {
  ChatViewModel? _chatViewModel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _chatViewModel = Provider.of<ChatViewModel>(context, listen: false);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chatViewModel = Provider.of<ChatViewModel>(context, listen: false);
      chatViewModel.startPolling(widget.customerId);
      chatViewModel.markAsRead(widget.customerId);
      chatViewModel.setChatScreenVisible(true, widget.customerId);
    });
  }

  @override
  void dispose() {
    _chatViewModel?.stopPolling();
    _chatViewModel?.setChatScreenVisible(false, widget.customerId);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ChatScreenContent(
      customerId: widget.customerId,
      referralCode: widget.referralCode,
    );
  }
}

class _ChatScreenContent extends StatefulWidget {
  final int customerId;
  final String referralCode;

  const _ChatScreenContent({
    required this.customerId,
    required this.referralCode,
  });

  @override
  State<_ChatScreenContent> createState() => _ChatScreenContentState();
}

class _ChatScreenContentState extends State<_ChatScreenContent> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _lastShownError;

  @override
  void dispose() {
    _scrollController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: true,
        iconTheme: const IconThemeData(color: style.appColor),
        title: const Text('Chat'),
        titleTextStyle: style.pageTitle(),
      ),
      body: Column(
        children: [
          Expanded(child: _buildMessageList(context)),
          _buildInputField(context),
        ],
      ),
    );
  }

  Widget _buildMessageList(BuildContext context) {
    return Consumer<ChatViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.isLoading && viewModel.messages.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(style.appColor),
            ),
          );
        }

        return ListView.builder(
          controller: _scrollController,
          itemCount: viewModel.messages.length,
          padding: const EdgeInsets.all(10),
          itemBuilder: (context, index) {
            final msg = viewModel.messages[index];
            final isCustomer = msg.senderType == 'customer';
            final text = isCustomer ? msg.customerMessage : msg.staffMessage;

            return Align(
              alignment:
                  isCustomer ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.75),
                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isCustomer
                      ? style.appColor.withValues(alpha: 0.55)
                      : Colors.grey[100],
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(12),
                    topRight: const Radius.circular(12),
                    bottomLeft:
                        isCustomer ? const Radius.circular(12) : Radius.zero,
                    bottomRight:
                        isCustomer ? Radius.zero : const Radius.circular(12),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: isCustomer
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    if (msg.file != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            msg.file!,
                            height: 150,
                            width: 150,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 150,
                                width: 150,
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Center(
                                  child: Icon(Icons.broken_image,
                                      color: Colors.grey),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    if (text != null && text.isNotEmpty)
                      Text(
                        text,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                      ),
                    if (msg.timestamp != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          _formatTime(msg.timestamp!),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInputField(BuildContext context) {
    return Consumer<ChatViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.errorMessage != null &&
            viewModel.errorMessage != _lastShownError) {
          _lastShownError = viewModel.errorMessage;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _showErrorSnackbar(viewModel.errorMessage!);
            }
          });
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (viewModel.selectedImage != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      border: Border(
                        top: BorderSide(color: Colors.grey[200]!, width: 1),
                      ),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            viewModel.selectedImage!,
                            height: 60,
                            width: 60,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Image ready to send',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 13,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: viewModel.clearSelectedImage,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.redAccent,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close,
                                color: Colors.white, size: 15),
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: viewModel.pickImage,
                        child: Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                            color: style.appColor.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.image_outlined,
                              color: style.appColor, size: 21),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          constraints: const BoxConstraints(maxHeight: 120),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(22),
                            border:
                                Border.all(color: Colors.grey[300]!, width: 1),
                          ),
                          child: TextField(
                            controller: _messageController,
                            maxLines: null,
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Type a message...',
                              hintStyle: TextStyle(
                                color: Color(0xFFB0B8C1),
                                fontSize: 14,
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                            ),
                            textInputAction: TextInputAction.newline,
                            style: const TextStyle(
                              fontSize: 14.5,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _send,
                        child: Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                            color: style.appColor,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: style.appColor.withOpacity(0.35),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: viewModel.isLoading
                              ? const Padding(
                                  padding: EdgeInsets.all(10),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.send_rounded,
                                  color: Colors.white, size: 19),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _send() async {
    final text = _messageController.text.trim();
    final chatVM = Provider.of<ChatViewModel>(context, listen: false);
    if (text.isEmpty && chatVM.selectedImage == null) return;
    _messageController.clear();
    await chatVM.sendMessage(widget.customerId, widget.referralCode, text);
    _scrollToBottom();
  }

  void _showErrorSnackbar(String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error),
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(12),
      ),
    );
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatTime(DateTime t) {
    final now = DateTime.now();
    final local = t.toLocal();

    final hour = local.hour == 0
        ? 12
        : local.hour > 12
            ? local.hour - 12
            : local.hour;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour < 12 ? 'AM' : 'PM';
    final timeStr = '$hour:$minute $period';

    final nowDate = DateTime(now.year, now.month, now.day);
    final msgDate = DateTime(local.year, local.month, local.day);
    final diff = nowDate.difference(msgDate).inDays;

    if (diff == 0) {
      return 'Today $timeStr';
    } else if (diff == 1) {
      return 'Yesterday $timeStr';
    } else {
      return '${local.day}/${local.month}/${local.year} $timeStr';
    }
  }
}
