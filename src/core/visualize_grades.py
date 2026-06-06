#!/usr/bin/env python3
"""
BashGrader Visualization Module

Generates performance distribution charts and analysis plots from grade CSV files.
Uses pandas for data processing and matplotlib for visualization.
"""

import argparse
import sys
import os
from pathlib import Path
from typing import Optional, Tuple

try:
    import pandas as pd
    import matplotlib.pyplot as plt
    import numpy as np
except ImportError as e:
    print(f"Error: Missing required Python package: {e}", file=sys.stderr)
    print("Install with: pip3 install pandas matplotlib numpy", file=sys.stderr)
    sys.exit(1)


class GradeVisualizer:
    """Handles visualization of grade data from CSV files."""
    
    def __init__(self, input_csv: str, output_dir: str):
        """
        Initialize the visualizer.
        
        Args:
            input_csv: Path to the main.csv file
            output_dir: Directory to save visualization outputs
        """
        self.input_csv = Path(input_csv)
        self.output_dir = Path(output_dir)
        self.df = None
        self.exams = []
        self.colors = {
            'primary': '#3498db',
            'success': '#2ecc71',
            'warning': '#f39c12',
            'danger': '#e74c3c'
        }
        
        # Create output directory if it doesn't exist
        self.output_dir.mkdir(parents=True, exist_ok=True)
    
    def load_data(self) -> bool:
        """
        Load and validate CSV data.
        
        Returns:
            True if data loaded successfully, False otherwise
        """
        try:
            self.df = pd.read_csv(self.input_csv)
            print(f"[INFO] Loaded data: {len(self.df)} students, {len(self.df.columns)} columns")
            
            # Validate required columns
            required_cols = ['Roll_Number', 'Name']
            missing_cols = [col for col in required_cols if col not in self.df.columns]
            if missing_cols:
                print(f"[ERROR] Missing required columns: {missing_cols}", file=sys.stderr)
                return False
            
            # Extract exam columns (all except Roll_Number, Name, and total)
            self.exams = [col for col in self.df.columns 
                         if col not in ['Roll_Number', 'Name', 'total']]
            
            if not self.exams:
                print("[ERROR] No exam columns found in CSV", file=sys.stderr)
                return False
            
            print(f"[INFO] Found exams: {', '.join(self.exams)}")
            
            # Replace 'a' with NaN for calculations
            for exam in self.exams:
                if exam in self.df.columns:
                    self.df[exam] = pd.to_numeric(
                        self.df[exam].astype(str).str.replace('a', 'nan'),
                        errors='coerce'
                    )
            
            return True
            
        except FileNotFoundError:
            print(f"[ERROR] File not found: {self.input_csv}", file=sys.stderr)
            return False
        except pd.errors.ParserError as e:
            print(f"[ERROR] Failed to parse CSV: {e}", file=sys.stderr)
            return False
        except Exception as e:
            print(f"[ERROR] Unexpected error loading data: {e}", file=sys.stderr)
            return False
    
    def generate_overall_distribution(self) -> Optional[str]:
        """
        Generate histogram of overall marks distribution.
        
        Returns:
            Path to saved figure or None if generation failed
        """
        try:
            if 'total' not in self.df.columns:
                print("[WARN] Total column not found, skipping overall distribution")
                return None
            
            # Convert total to numeric
            total_marks = pd.to_numeric(
                self.df['total'].astype(str).str.replace('a', 'nan'),
                errors='coerce'
            )
            total_marks = total_marks.dropna()
            
            if len(total_marks) == 0:
                print("[WARN] No valid total marks found")
                return None
            
            fig, ax = plt.subplots(figsize=(12, 6))
            
            # Create histogram
            n, bins, patches = ax.hist(
                total_marks,
                bins=15,
                color=self.colors['primary'],
                edgecolor='black',
                alpha=0.7
            )
            
            # Customize plot
            ax.set_xlabel('Total Marks', fontsize=12, fontweight='bold')
            ax.set_ylabel('Number of Students', fontsize=12, fontweight='bold')
            ax.set_title('Overall Grade Distribution', fontsize=14, fontweight='bold')
            ax.grid(True, alpha=0.3, linestyle='--')
            
            # Add statistics
            mean_marks = total_marks.mean()
            median_marks = total_marks.median()
            std_marks = total_marks.std()
            
            stats_text = f'Mean: {mean_marks:.2f}\nMedian: {median_marks:.2f}\nStd Dev: {std_marks:.2f}'
            ax.text(0.98, 0.97, stats_text, transform=ax.transAxes,
                   verticalalignment='top', horizontalalignment='right',
                   bbox=dict(boxstyle='round', facecolor='wheat', alpha=0.5),
                   fontsize=10, family='monospace')
            
            plt.tight_layout()
            
            output_file = self.output_dir / 'overall_distribution.png'
            plt.savefig(output_file, dpi=300, bbox_inches='tight')
            plt.close()
            
            print(f"[SUCCESS] Generated: {output_file}")
            return str(output_file)
            
        except Exception as e:
            print(f"[ERROR] Failed to generate overall distribution: {e}", file=sys.stderr)
            return None
    
    def generate_exam_comparison(self) -> Optional[str]:
        """
        Generate box plot comparing performance across exams.
        
        Returns:
            Path to saved figure or None if generation failed
        """
        try:
            if len(self.exams) < 2:
                print("[WARN] Need at least 2 exams for comparison")
                return None
            
            fig, ax = plt.subplots(figsize=(12, 6))
            
            # Prepare data for box plot
            box_data = [self.df[exam].dropna().values for exam in self.exams]
            
            # Create box plot
            bp = ax.boxplot(
                box_data,
                labels=self.exams,
                patch_artist=True,
                widths=0.6
            )
            
            # Color the boxes
            for patch in bp['boxes']:
                patch.set_facecolor(self.colors['primary'])
                patch.set_alpha(0.7)
            
            # Customize plot
            ax.set_ylabel('Marks', fontsize=12, fontweight='bold')
            ax.set_xlabel('Exams', fontsize=12, fontweight='bold')
            ax.set_title('Exam-wise Performance Comparison', fontsize=14, fontweight='bold')
            ax.grid(True, alpha=0.3, linestyle='--', axis='y')
            
            plt.xticks(rotation=45, ha='right')
            plt.tight_layout()
            
            output_file = self.output_dir / 'exam_comparison.png'
            plt.savefig(output_file, dpi=300, bbox_inches='tight')
            plt.close()
            
            print(f"[SUCCESS] Generated: {output_file}")
            return str(output_file)
            
        except Exception as e:
            print(f"[ERROR] Failed to generate exam comparison: {e}", file=sys.stderr)
            return None
    
    def generate_exam_distributions(self) -> list:
        """
        Generate individual histograms for each exam.
        
        Returns:
            List of paths to saved figures
        """
        output_files = []
        
        try:
            n_exams = len(self.exams)
            n_cols = 2
            n_rows = (n_exams + 1) // n_cols
            
            fig, axes = plt.subplots(n_rows, n_cols, figsize=(14, 4 * n_rows))
            
            # Handle case of single exam
            if n_exams == 1:
                axes = [axes]
            else:
                axes = axes.flatten()
            
            for idx, exam in enumerate(self.exams):
                ax = axes[idx]
                marks = self.df[exam].dropna()
                
                if len(marks) == 0:
                    ax.text(0.5, 0.5, 'No data available',
                           ha='center', va='center', transform=ax.transAxes)
                    ax.set_title(exam)
                    continue
                
                # Create histogram
                ax.hist(marks, bins=12, color=self.colors['primary'],
                       edgecolor='black', alpha=0.7)
                
                # Add statistics
                ax.set_xlabel('Marks', fontsize=10, fontweight='bold')
                ax.set_ylabel('Students', fontsize=10, fontweight='bold')
                ax.set_title(f'{exam}\n(n={len(marks)}, μ={marks.mean():.1f})',
                            fontsize=11, fontweight='bold')
                ax.grid(True, alpha=0.3, linestyle='--')
            
            # Hide unused subplots
            for idx in range(n_exams, len(axes)):
                axes[idx].set_visible(False)
            
            plt.suptitle('Individual Exam Distributions', fontsize=14, fontweight='bold', y=1.00)
            plt.tight_layout()
            
            output_file = self.output_dir / 'exam_distributions.png'
            plt.savefig(output_file, dpi=300, bbox_inches='tight')
            plt.close()
            
            print(f"[SUCCESS] Generated: {output_file}")
            output_files.append(str(output_file))
            
        except Exception as e:
            print(f"[ERROR] Failed to generate exam distributions: {e}", file=sys.stderr)
        
        return output_files
    
    def generate_performance_summary(self) -> Optional[str]:
        """
        Generate a text summary of performance statistics.
        
        Returns:
            Path to saved summary file or None if generation failed
        """
        try:
            summary_file = self.output_dir / 'performance_summary.txt'
            
            with open(summary_file, 'w') as f:
                f.write("=" * 70 + "\n")
                f.write("BASHGRADER PERFORMANCE SUMMARY\n")
                f.write("=" * 70 + "\n\n")
                
                f.write(f"Total Students: {len(self.df)}\n")
                f.write(f"Total Exams: {len(self.exams)}\n\n")
                
                f.write("EXAM-WISE STATISTICS\n")
                f.write("-" * 70 + "\n")
                f.write(f"{'Exam':<20} {'Mean':>10} {'Median':>10} {'Std Dev':>10} {'Min':>10} {'Max':>10}\n")
                f.write("-" * 70 + "\n")
                
                for exam in self.exams:
                    marks = self.df[exam].dropna()
                    if len(marks) > 0:
                        f.write(f"{exam:<20} {marks.mean():>10.2f} {marks.median():>10.2f} "
                               f"{marks.std():>10.2f} {marks.min():>10.0f} {marks.max():>10.0f}\n")
                
                f.write("\n")
                
                if 'total' in self.df.columns:
                    total = pd.to_numeric(
                        self.df['total'].astype(str).str.replace('a', 'nan'),
                        errors='coerce'
                    ).dropna()
                    
                    f.write("OVERALL PERFORMANCE\n")
                    f.write("-" * 70 + "\n")
                    f.write(f"Mean Total: {total.mean():.2f}\n")
                    f.write(f"Median Total: {total.median():.2f}\n")
                    f.write(f"Std Dev: {total.std():.2f}\n")
                    f.write(f"Min Total: {total.min():.0f}\n")
                    f.write(f"Max Total: {total.max():.0f}\n")
                    f.write(f"Students with grades: {len(total)}/{len(self.df)}\n")
            
            print(f"[SUCCESS] Generated: {summary_file}")
            return str(summary_file)
            
        except Exception as e:
            print(f"[ERROR] Failed to generate summary: {e}", file=sys.stderr)
            return None
    
    def generate_all_visualizations(self) -> bool:
        """
        Generate all available visualizations.
        
        Returns:
            True if all visualizations generated successfully
        """
        success = True
        
        print("[INFO] Generating visualizations...")
        
        self.generate_overall_distribution()
        self.generate_exam_comparison()
        self.generate_exam_distributions()
        self.generate_performance_summary()
        
        print("[SUCCESS] All visualizations completed")
        print(f"[INFO] Output directory: {self.output_dir}")
        
        return success


def main():
    """Main entry point for visualization script."""
    parser = argparse.ArgumentParser(
        description='Generate performance visualizations from grade CSV files',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  visualize_grades.py --input grades.csv --output ./visualizations
  visualize_grades.py --input data/main.csv --output output
        """
    )
    
    parser.add_argument(
        '--input', '-i',
        required=True,
        help='Path to input CSV file (main.csv)'
    )
    
    parser.add_argument(
        '--output', '-o',
        required=True,
        help='Directory to save visualization outputs'
    )
    
    parser.add_argument(
        '--verbose', '-v',
        action='store_true',
        help='Enable verbose output'
    )
    
    args = parser.parse_args()
    
    # Initialize visualizer
    visualizer = GradeVisualizer(args.input, args.output)
    
    # Load data
    if not visualizer.load_data():
        return 1
    
    # Generate visualizations
    if not visualizer.generate_all_visualizations():
        return 1
    
    return 0


if __name__ == '__main__':
    sys.exit(main())