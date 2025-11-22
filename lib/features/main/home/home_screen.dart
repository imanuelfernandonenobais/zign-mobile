import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zign/common/base/custom_button.dart';
import 'package:zign/common/utils/assets_id.dart';
import 'package:zign/common/utils/font.dart';
import 'package:zign/common/widgets/bottom_sheet_dialog_status.dart';
import 'package:zign/common/widgets/grouped_paginated_bloc_list_view.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/constants/app_colors.dart';
import 'package:zign/core/constants/app_constants.dart';
import 'package:zign/core/model/document/document.dart';
import 'package:zign/core/utils/utils.dart';
import 'package:zign/features/main/home/bloc/home_bloc.dart';
import 'package:zign/features/main/home/bloc/home_event.dart';
import 'package:zign/features/main/home/bloc/home_state.dart';
import 'package:zign/features/main/home/components/document_item.dart';
import 'package:zign/features/main/home/components/document_shimmer_item.dart';
import 'package:zign/gen/assets.gen.dart';
import 'package:zign/injection.dart';
import 'package:zign/languages/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState(){
    return _HomeScreenState();
  }
}

class _HomeScreenState extends State<HomeScreen> {
  String getDownloadUrl(bool isSigned , String id){
    if(isSigned){
      return "${AppConstants.BASE_URL}/v1/document/download/$id?type=signed";
    }
    return "${AppConstants.BASE_URL}/v1/document/download/$id";
  }
  Widget _buildDocumentsView(BuildContext context , HomeState state){
    final loc = AppLocalizations.of(context);
    if(state.loading.status == ProcessingStatus.processing){
      return Container(
        width : double.infinity,
        height : double.infinity,
        child : ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: 10,
          itemBuilder: (context, index) {
            return const DocumentShimmerItem();
          },
        )
      );
    } else if(state.loading.status == ProcessingStatus.failure){
      return Container(
        width : double.infinity,
        height : double.infinity,
        child : Center(
          child : Text(
            "Failed to fetch documents",
            style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault)
          )
        )
      );
    } else if(state.loading.status == ProcessingStatus.success && (state.documents == null || (state.documents != null && state.documents?.isEmpty == true))){
      return Container(
          width : double.infinity,
          height : double.infinity,
          child : Center(
              child : Text(
                  "Documents is empty",
                  style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault)
              )
          )
      );
    }
    return Container(
        width : double.infinity,
        height : double.infinity,
        padding : const EdgeInsets.symmetric(vertical: 16 , horizontal: 16),
        child : GroupedPaginatedBlocListView<HomeBloc , HomeState , Document>(
            items : (state) => state.documents ?? [],
            paginationFetchStatus: (state) => state.paginateStatus ?? ProcessingState(status: ProcessingStatus.idle),
            onLoadMore: () => context.read<HomeBloc>().add(HomeFetchMoreDocumentsEvent()),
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

              // DESC (yang terbaru di atas)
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
            itemBuilder : (context , index , document){
              print("Download URL : ${AppConstants.BASE_URL}/v1/document/download/${document.id}?type=signed");
              return DocumentItem(
                coverUrl: document.cover_url ?? "",
                status: document.status ?? "",
                createdAt: document.created_at ?? "",
                downloadUrl: getDownloadUrl(document.status != null && document.status == 'SIGNED', document.id ?? ""),
                onTap: () => print("Detail"),

                // Pass fungsi permission check kamu disini
                onRequestPermission: () async {
                  final result = await checkAndRequestStoragePermission();
                  if(!result){
                    showPermissionRejectedSheet(context);
                  }
                  return result;
                },
              );
            }
        )
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create : (context) => getIt<HomeBloc>()..add(HomeFetchDocumentsEvent()),
      child : BlocListener<HomeBloc , HomeState>(
        listener : (context , state){
          if(state.loading.status == ProcessingStatus.success){
            print("[+] FETCHED SUCCESSFULLY [+]");
            print(state.documents?.length);
          }
        },
        child : BlocBuilder<HomeBloc , HomeState>(
          buildWhen: (prev , current){
            return prev.loading.status != current.loading.status;
          },
          builder : (context , state){
            return Stack(
              children: [
                _buildDocumentsView(context , state),
                Positioned(
                  bottom : MediaQuery.of(context).viewPadding.bottom + 32,
                  right : 32,
                  child : FloatingActionButton(
                    onPressed: () async {
                      final result = await context.pushNamed("uploadDocument");
                      print("RESULT : $result");
                      if(result != null && result is Map){
                        context.read<HomeBloc>().add(HomeFetchDocumentsEvent());
                      }
                    },
                    backgroundColor: AppColors.primaryColor,
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                )
              ],
            );
          }
        )
      )
    );
  }
}