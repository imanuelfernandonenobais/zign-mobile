import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:zign/common/base/custom_button.dart';
import 'package:zign/common/utils/assets_id.dart';
import 'package:zign/common/utils/font.dart';
import 'package:zign/common/widgets/grouped_paginated_bloc_list_view.dart';
import 'package:zign/core/base/base_page.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/constants/app_colors.dart';
import 'package:zign/core/constants/app_constants.dart';
import 'package:zign/core/model/signature/signature.dart';
import 'package:zign/core/utils/secure_storage.dart';
import 'package:zign/features/main/signature/bloc/signature_bloc.dart';
import 'package:zign/features/main/signature/bloc/signature_event.dart';
import 'package:zign/features/main/signature/bloc/signature_state.dart';
import 'package:zign/features/main/signature/components/signature_item.dart';
import 'package:zign/features/main/signature/components/signature_shimmer_item.dart';
import 'package:zign/gen/assets.gen.dart';
import 'package:zign/injection.dart';
import 'package:zign/languages/app_localizations.dart';

class ChooseSignatureScreen extends StatefulWidget {
  @override
  State<ChooseSignatureScreen> createState(){
    return _ChooseSignatureScreenState();
  }
}

class _ChooseSignatureScreenState extends State<ChooseSignatureScreen> {
  String? _selectedSignatureId;
  bool? singingStatus = false;

  Widget _buildDocumentsView(BuildContext context , SignatureState state){
    final loc = AppLocalizations.of(context);
    if(state.loading.status == ProcessingStatus.processing){
      return Container(
          width : double.infinity,
          height : double.infinity,
          child : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: 10,
            itemBuilder: (context, index) {
              return const SignatureShimmerItem();
            },
          )
      );
    } else if(state.loading.status == ProcessingStatus.failure){
      return Container(
          width : double.infinity,
          height : double.infinity,
          child : Center(
              child : Text(
                  "Failed to fetch signatures",
                  style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault)
              )
          )
      );
    } else if(state.loading.status == ProcessingStatus.success && (state.signatures == null || (state.signatures != null && state.signatures?.isEmpty == true))){
      return Container(
          width : double.infinity,
          height : double.infinity,
          child : Center(
              child : Text(
                  "Signatures is empty",
                  style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault)
              )
          )
      );
    }
    return Container(
        width : double.infinity,
        height : double.infinity,
        padding : const EdgeInsets.symmetric(horizontal: 16),
        child : GroupedPaginatedBlocListView<SignatureBloc , SignatureState , Signature>(
            items : (state) => state.signatures ?? [],
            paginationFetchStatus: (state) => state.paginateStatus ?? ProcessingState(status: ProcessingStatus.idle),
            onLoadMore: () => context.read<SignatureBloc>().add(FetchMoreSignaturesEvent()),
            pageLimit: state.pageLimit,
            pageTriggerIndex: state.triggerPageIndex,
            groupedListOrder: GroupedListOrder.DESC,
            groupBy: (document){
              final createdAt = document.created_at;
              if (createdAt == null || createdAt.isEmpty) return DateTime(1970);

              final date = DateTime.tryParse(createdAt);
              if (date == null) return DateTime(1970);

              return DateTime(date.year, date.month, date.day);
            },
            itemComparator: (a, b) {
              final aDate = DateTime.tryParse(a.created_at ?? "") ?? DateTime(1970);
              final bDate = DateTime.tryParse(b.created_at ?? "") ?? DateTime(1970);

              return aDate.compareTo(bDate);
            },
            groupSeparatorBuilder: (groupValue) {
              final DateTime date = groupValue as DateTime;

              final now = DateTime.now();
              final today = DateTime(now.year, now.month, now.day);

              final diff = today.difference(date).inDays;

              String text;
              if (diff == 0) {
                text = loc?.todayLabel ?? "";
              } else if (diff == 1) {
                text = loc?.yesterdayLabel ?? "";
              } else {
                text = DateFormat('dd MMMM yyyy').format(date);
              }

              return Padding(
                  padding : const EdgeInsets.only(bottom: 16),
                  child : Text(
                    text,
                    style: AppFont.getFont(scale: AppFontTypeScale.titleDefault),
                  )
              );
            },
            itemBuilder : (context , index , signature){
              return SignatureItem(
                coverUrl: signature.preview_url ?? "",
                createdAt: signature.created_at ?? "",
                downloadUrl: signature.preview_url ?? "",
                chooseMode: true,
                isSelected: _selectedSignatureId == signature.id,
                onSelect: (isSelected) {
                  print("SIGN ID : ${signature.id}");
                  print("PREVIEW URL : ${signature.preview_url}");
                  setState(() {
                    if (isSelected) {
                      _selectedSignatureId = signature.id;
                    } else {
                      _selectedSignatureId = null;
                    }
                  });
                },
              );
            }
        )
    );
  }

  Future<void> _handleDownloadAndSelect(Signature selectedSignature) async {
    if (selectedSignature.preview_url == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      },
    );

    try {
      final tempDir = await getTemporaryDirectory();
      final fileName = "sig_${selectedSignature.id}.png";
      final savePath = "${tempDir.path}/$fileName";
      final file = File(savePath);

      if (await file.exists()) {
        if (mounted) {
          Navigator.of(context).pop();
          context.pop({
            "signaturePath": savePath,
            "signatureId" : _selectedSignatureId
          });
        }
        return;
      }

      final dio = Dio();
      await dio.download(
        selectedSignature.preview_url!,
        savePath,
      );

      if (mounted) {
        Navigator.of(context).pop();
        context.pop({
          "signaturePath": savePath,
          "signatureId" : _selectedSignatureId
        });
      }

    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to download signature"))
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        create : (context) => getIt<SignatureBloc>()..add(FetchSignaturesEvent()),
        child : BlocListener<SignatureBloc , SignatureState>(
            listener : (context , state){

            },
            child : BlocBuilder<SignatureBloc , SignatureState>(
                builder : (context , state){
                  final loc = AppLocalizations.of(context);
                  return BasePage(
                      safeTop: false,
                      hideAppBar: true,
                      safeBottom: true,
                      backButtonColor: AppColors.primaryColor,
                      titleColor: AppColors.primaryColor,
                      title: loc?.uploadDocumentHeaderTitle ?? "",
                      onLeftClick: (){
                        context.pop({
                          AppConstants.singingStatus : singingStatus
                        });
                      },
                      onBackPressed: (){
                        context.pop({
                          AppConstants.singingStatus : singingStatus
                        });
                        return false;
                      },
                      child : Container(
                          padding : EdgeInsets.only(
                            top : MediaQuery.of(context).viewPadding.top,
                            bottom : 10,
                          ),
                          child : Column(
                            children: [
                              Padding(
                                padding : const EdgeInsets.symmetric(horizontal: 20),
                                child : Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    InkWell(
                                        onTap:(){
                                          Navigator.pop(context);
                                        },
                                        child : getAssets(Assets.icons.arrowBackIconBlack).toSvgPicture(width: 20 , height: 20 , color : AppColors.primaryColor)
                                    ),
                                    const SizedBox(width : 16),
                                    Text(
                                        loc?.singingDocumentChoose ?? "",
                                        style : AppFont.getFont(scale: AppFontTypeScale.titleDefault , color : AppColors.primaryColor)
                                    )
                                  ],
                                ),
                              ),
                              Expanded(
                                  child : _buildDocumentsView(context, state)
                              ),
                              Container(
                                padding: EdgeInsets.only(
                                    left: 20,
                                    right: 20,
                                    top: 16,
                                    bottom: MediaQuery.of(context).viewPadding.bottom + 16
                                ),
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),
                                        blurRadius: 10,
                                        offset: const Offset(0, -4),
                                      )
                                    ]
                                ),
                                child: SizedBox(
                                    width: double.infinity,
                                    child: CustomButton(
                                      isEnabled: _selectedSignatureId != null,
                                      onPressed: () {
                                        final selectedSignature = state.signatures?.firstWhere((element) => element.id == _selectedSignatureId);
                                        if (selectedSignature != null) {
                                          _handleDownloadAndSelect(selectedSignature);
                                        }
                                      },
                                      text : loc?.signingDocumentText ?? "",
                                    )
                                ),
                              ),
                            ],
                          )
                      )
                  );
                }
            )
        )
    );
  }
}