import 'package:flutter/material.dart';

import '../core/repositories/platform_repository.dart';
import '../features/coach/coach_screen.dart';
import '../features/insights/insights_screen.dart';
import '../features/records/record_detail_screen.dart';
import '../features/records/records_screen.dart';
import '../features/similar/similar_screen.dart';
import '../features/workspace/workspace_screen.dart';
import '../features/profile/profile_screen.dart';

void pushRecord(
  BuildContext context,
  PlatformRepository repository,
  String collection,
  String recordId,
) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => RecordDetailScreen(
        repository: repository,
        collection: collection,
        recordId: recordId,
      ),
    ),
  );
}

void pushRecordRef(BuildContext context, PlatformRepository repository, String reference) {
  final match = RegExp(r'[A-Z]{2,4}-\d+').firstMatch(reference);
  if (match == null) return;
  final id = match.group(0)!;
  const prefixes = {
    'PRB': 'problems', 'IDEA': 'ideas', 'EVA': 'evaluations', 'RDY': 'readiness',
    'POC': 'pocs', 'EXP': 'experiments', 'ARC': 'architectures', 'RSK': 'risks',
    'DEP': 'dependencies', 'DEC': 'decisions', 'MET': 'metrics', 'BEN': 'benefits',
    'STY': 'stories', 'ACC': 'accelerators', 'AGT': 'agents', 'CNV': 'canvases',
    'DSC': 'discussions', 'COL': 'collabRequests', 'WF': 'workflows', 'MD': 'masterdata',
    'ACL': 'access', 'AIG': 'aigovernance', 'COA': 'coachSessions', 'SIM': 'similarityReviews',
  };
  final collection = prefixes[id.split('-').first];
  if (collection != null) pushRecord(context, repository, collection, id);
}

void pushCollection(
  BuildContext context,
  PlatformRepository repository, {
  required String collection,
  required String title,
  String? searchHint,
}) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => RecordsScreen(
        repository: repository,
        collection: collection,
        title: title,
        searchHint: searchHint,
      ),
    ),
  );
}

void pushCoach(BuildContext context, PlatformRepository repository) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => CoachScreen(repository: repository)),
  );
}

void pushSimilar(BuildContext context, PlatformRepository repository) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => SimilarScreen(repository: repository)),
  );
}

void pushInsights(BuildContext context, PlatformRepository repository) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => InsightsScreen(repository: repository)),
  );
}

void pushWorkspace(BuildContext context, PlatformRepository repository) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => WorkspaceScreen(repository: repository)),
  );
}

void pushProfile(BuildContext context, PlatformRepository repository) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => ProfileScreen(repository: repository)),
  );
}
