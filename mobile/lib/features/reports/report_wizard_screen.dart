// Report wizard placeholder
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';

class ReportWizardScreen extends ConsumerStatefulWidget {
  const ReportWizardScreen({super.key});

  @override
  ConsumerState<ReportWizardScreen> createState() => _ReportWizardScreenState();
}

class _ReportWizardScreenState extends ConsumerState<ReportWizardScreen> {
  int _currentStep = 0;

  final List<_WizardStep> _steps = [
    _WizardStep(title: 'Location', icon: Icons.location_on),
    _WizardStep(title: 'Details', icon: Icons.description),
    _WizardStep(title: 'Photo', icon: Icons.camera_alt),
    _WizardStep(title: 'Review', icon: Icons.check_circle),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Road Damage'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/'),
        ),
      ),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: _currentStep < _steps.length - 1
            ? () => setState(() => _currentStep++)
            : _submitReport,
        onStepCancel: _currentStep > 0
            ? () => setState(() => _currentStep--)
            : () => context.go('/'),
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (details.stepContinue != null)
                  FilledButton(
                    onPressed: details.stepContinue,
                    child: Text(_currentStep == _steps.length - 1
                        ? 'Submit'
                        : 'Continue'),
                  ),
                const SizedBox(width: 12),
                if (details.stepCancel != null)
                  TextButton(
                    onPressed: details.stepCancel,
                    child: const Text('Back'),
                  ),
              ],
            ),
          );
        },
        steps: _steps
            .map((step) => Step(
                  title: Text(step.title),
                  subtitle: Text(
                      'Step ${_steps.indexOf(step) + 1} of ${_steps.length}'),
                  leading: Icon(step.icon),
                  content: _buildStepContent(_steps.indexOf(step)),
                  isActive: _currentStep >= _steps.indexOf(step),
                  state: _currentStep > _steps.indexOf(step)
                      ? StepState.complete
                      : StepState.indexed,
                ))
            .toList(),
      ),
    );
  }

  Widget _buildStepContent(int index) {
    switch (index) {
      case 0:
        return _buildLocationStep();
      case 1:
        return _buildDetailsStep();
      case 2:
        return _buildPhotoStep();
      case 3:
        return _buildReviewStep();
      default:
        return const SizedBox();
    }
  }

  Widget _buildLocationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Select area and pin the location on the map'),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(labelText: 'Area'),
          items: ['Sector F-10', 'Sector G-11', 'Blue Area', 'DHA Phase 1']
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (v) {},
        ),
        const SizedBox(height: 16),
        TextFormField(
          decoration: const InputDecoration(labelText: 'Road / Street Name'),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.map),
          label: const Text('Pick on Map'),
        ),
      ],
    );
  }

  Widget _buildDetailsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(labelText: 'Category'),
          items: [
            'Pothole',
            'Crack',
            'Broken Edge',
            'Uneven Surface',
            'Flooding',
            'Signage',
            'Other'
          ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) {},
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(labelText: 'Severity'),
          items: ['Low', 'Medium', 'High', 'Critical']
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (v) {},
        ),
        const SizedBox(height: 16),
        TextFormField(
          decoration: const InputDecoration(labelText: 'Description'),
          maxLines: 4,
        ),
      ],
    );
  }

  Widget _buildPhotoStep() {
    return Column(
      children: [
        const Text('Optional: Add a photo of the damage'),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.camera_alt),
          label: const Text('Take Photo'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.photo_library),
          label: const Text('Choose from Gallery'),
        ),
      ],
    );
  }

  Widget _buildReviewStep() {
    return const Column(
      children: [
        Text('Review your report before submitting'),
        SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: Icon(Icons.location_on, color: AppTheme.graphite),
            title: Text('Sector F-10 - Jinnah Avenue'),
            subtitle: Text('Pothole • High Severity'),
          ),
        ),
      ],
    );
  }

  void _submitReport() {
    // TODO: Implement API call
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Report submitted! (TODO: API integration)')),
    );
    context.go('/');
  }
}

class _WizardStep {
  final String title;
  final IconData icon;
  const _WizardStep({required this.title, required this.icon});
}
