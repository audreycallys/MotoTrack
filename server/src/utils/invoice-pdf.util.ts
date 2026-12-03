import PDFDocument from "pdfkit";
import { invoiceLogo } from "./invoice-logo";

// ========================================
// TYPES
// ========================================

interface InvoiceItem {
  name: string;
  itemType: string;
  quantity: number;
  unitPrice: string | number;
  subtotal: string | number;
}

interface InvoiceData {
  invoiceNumber: string;
  invoiceIssuedAt: Date;
  serviceOrderId: number;

  customerName: string;
  customerEmail: string;

  vehicleBrand: string;
  vehicleModel: string;
  plateNumber: string;
  mileage: number | null;

  paymentMethod: string;
  paymentStatus: string;

  items: InvoiceItem[];

  finalTotal: string | number;
  finalNotes: string | null;
}

// ========================================
// DESIGN SYSTEM
// ========================================

const COLORS = {
  primary: "#F56413",
  dark: "#1C2333",

  white: "#FFFFFF",
  background: "#F5F6F8",

  border: "#E5E7EB",

  textPrimary: "#1C2333",
  textSecondary: "#6B7280",

  primarySoft: "#FFF1E8",

  success: "#16A34A",
  successSoft: "#EFF7F1",
};

const FONT = {
  regular: "Helvetica",
  bold: "Helvetica-Bold",
};

const MARGIN = 36;

// ========================================
// FORMATTERS
// ========================================

const rupiah = (value: string | number) =>
  `Rp ${Number(value).toLocaleString("id-ID", {
    minimumFractionDigits: 0,
    maximumFractionDigits: 2,
  })}`;

const formatNumber = (value: string | number) =>
  Number(value).toLocaleString("id-ID", {
    minimumFractionDigits: 0,
    maximumFractionDigits: 2,
  });

const formatDate = (value: Date) =>
  new Intl.DateTimeFormat("en-GB", {
    day: "2-digit",
    month: "short",
    year: "numeric",
    timeZone: "Asia/Jakarta",
  }).format(value);

const paymentMethodLabel = (method: string) => {
  switch (method) {
    case "xendit":
      return "Online Payment (Xendit)";

    case "cash":
      return "Cash Payment";

    default:
      return method.toUpperCase();
  }
};

const itemTypeLabel = (type: string) => {
  switch (type) {
    case "service":
      return "Service & Labor";

    case "part":
      return "Spare Part";

    default:
      return type;
  }
};

// ========================================
// GENERATE INVOICE PDF
// ========================================

export const generateInvoicePdf = (data: InvoiceData): Promise<Buffer> => {
  return new Promise<Buffer>((resolve, reject) => {
    const doc = new PDFDocument({
      size: "A4",
      margin: MARGIN,
      bufferPages: true,

      info: {
        Title: `Invoice ${data.invoiceNumber}`,
        Author: "MotoTrack",
        Subject: "Motorcycle Workshop Service Invoice",
        Creator: "MotoTrack",
      },
    });

    const chunks: Buffer[] = [];

    doc.on("data", (chunk: Buffer) => {
      chunks.push(chunk);
    });

    doc.on("end", () => {
      resolve(Buffer.concat(chunks));
    });

    doc.on("error", reject);

    try {
      const pageWidth = doc.page.width;
      const pageHeight = doc.page.height;

      const contentWidth = pageWidth - MARGIN * 2;

      const contentRight = pageWidth - MARGIN;

      const contentBottom = pageHeight - 66;

      const logo = Buffer.from(invoiceLogo, "base64");

      let y = MARGIN;

      // ========================================
      // TEXT HELPERS
      // ========================================

      interface TextOptions {
        size?: number;
        color?: string;
        bold?: boolean;
        width?: number;
        align?: "left" | "center" | "right";
        lineGap?: number;
      }

      const textHeight = (value: string, options: TextOptions = {}) => {
        doc
          .font(options.bold ? FONT.bold : FONT.regular)
          .fontSize(options.size ?? 10);

        return doc.heightOfString(value, {
          width: options.width ?? contentWidth,

          lineGap: options.lineGap ?? 2,
        });
      };

      const text = (
        value: string,
        x: number,
        top: number,
        options: TextOptions = {},
      ) => {
        doc
          .font(options.bold ? FONT.bold : FONT.regular)
          .fontSize(options.size ?? 10)
          .fillColor(options.color ?? COLORS.textPrimary)
          .text(value, x, top, {
            width: options.width ?? contentWidth,

            align: options.align ?? "left",

            lineGap: options.lineGap ?? 2,
          });

        return doc.y;
      };

      // ========================================
      // DIVIDER
      // ========================================

      const divider = (top: number) => {
        doc
          .save()
          .moveTo(MARGIN, top)
          .lineTo(contentRight, top)
          .lineWidth(0.7)
          .strokeColor(COLORS.border)
          .stroke()
          .restore();
      };

      // ========================================
      // PAGE HEADER
      // ========================================

      const drawPageHeader = (continuation = false) => {
        // Orange top accent
        doc.rect(0, 0, pageWidth, 7).fill(COLORS.primary);

        // MotoTrack logo
        doc.image(logo, MARGIN, MARGIN + 2, {
          fit: [43, 40],
          align: "center",
          valign: "center",
        });

        // Brand wordmark
        const brandX = MARGIN + 52;

        doc.font(FONT.bold).fontSize(24);

        const motoWidth = doc.widthOfString("Moto");

        doc.fillColor(COLORS.dark).text("Moto", brandX, MARGIN + 3, {
          lineBreak: false,
        });

        doc
          .fillColor(COLORS.primary)
          .text("Track", brandX + motoWidth, MARGIN + 3, {
            lineBreak: false,
          });

        text("Your ride, our priority.", brandX, MARGIN + 31, {
          size: 9,
          color: COLORS.textSecondary,
          width: 220,
        });

        // Invoice heading
        text("INVOICE", contentRight - 185, MARGIN, {
          size: 26,
          bold: true,
          align: "right",
          width: 185,
        });

        text(data.invoiceNumber, contentRight - 185, MARGIN + 32, {
          size: 10,
          color: COLORS.textSecondary,
          align: "right",
          width: 185,
        });

        // Paid status
        doc
          .roundedRect(contentRight - 68, MARGIN + 49, 68, 21, 5)
          .fill(COLORS.successSoft);

        text(data.paymentStatus.toUpperCase(), contentRight - 68, MARGIN + 55, {
          size: 9,
          bold: true,
          color: COLORS.success,
          width: 68,
          align: "center",
        });

        divider(MARGIN + 82);

        y = MARGIN + 98;

        if (continuation) {
          text("Service Invoice - Continued", MARGIN, y, {
            size: 11,
            bold: true,
          });

          y = doc.y + 12;
        }
      };

      // ========================================
      // PAGINATION
      // ========================================

      const newPage = () => {
        doc.addPage({
          size: "A4",
          margin: MARGIN,
        });

        drawPageHeader(true);
      };

      const ensureSpace = (requiredHeight: number) => {
        if (y + requiredHeight > contentBottom) {
          newPage();
        }
      };

      // ========================================
      // CUSTOMER INFORMATION
      // ========================================

      const drawCustomerInformation = () => {
        const gap = 24;

        const columnWidth = (contentWidth - gap) / 2;

        const rightX = MARGIN + columnWidth + gap;

        const startY = y;

        // Left column
        text("BILL TO", MARGIN, startY, {
          size: 9,
          bold: true,
          color: COLORS.primary,
          width: columnWidth,
        });

        const nameBottom = text(data.customerName, MARGIN, startY + 17, {
          size: 14,
          bold: true,
          width: columnWidth,
        });

        const leftBottom = text(data.customerEmail, MARGIN, nameBottom + 4, {
          size: 10,
          color: COLORS.textSecondary,
          width: columnWidth,
        });

        // Right column
        text("INVOICE INFORMATION", rightX, startY, {
          size: 9,
          bold: true,
          color: COLORS.primary,
          width: columnWidth,
        });

        let rightY = text(
          `Issue Date: ${formatDate(data.invoiceIssuedAt)}`,
          rightX,
          startY + 17,
          {
            size: 10,
            width: columnWidth,
          },
        );

        rightY = text(
          `Service Order: #${data.serviceOrderId}`,
          rightX,
          rightY + 4,
          {
            size: 10,
            width: columnWidth,
          },
        );

        rightY = text(
          `Payment: ${paymentMethodLabel(data.paymentMethod)}`,
          rightX,
          rightY + 4,
          {
            size: 10,
            width: columnWidth,
          },
        );

        y = Math.max(leftBottom, rightY) + 18;
      };

      // ========================================
      // VEHICLE INFORMATION
      // ========================================

      const drawVehicleInformation = () => {
        const vehicleName = `${data.vehicleBrand} ${data.vehicleModel}`.trim();

        const mileage =
          data.mileage === null ? "-" : `${formatNumber(data.mileage)} km`;

        const vehicleMetadata = `Plate: ${data.plateNumber}   |   Mileage: ${mileage}`;

        const innerWidth = contentWidth - 32;

        const nameHeight = textHeight(vehicleName, {
          size: 15,
          bold: true,
          width: innerWidth,
        });

        const metadataHeight = textHeight(vehicleMetadata, {
          size: 10,
          width: innerWidth,
        });

        const cardHeight = Math.max(76, 28 + nameHeight + metadataHeight + 17);

        ensureSpace(cardHeight + 18);

        doc
          .roundedRect(MARGIN, y, contentWidth, cardHeight, 8)
          .fill(COLORS.background);

        // Orange accent
        doc
          .roundedRect(MARGIN, y + 10, 4, cardHeight - 20, 2)
          .fill(COLORS.primary);

        text("VEHICLE INFORMATION", MARGIN + 16, y + 11, {
          size: 9,
          bold: true,
          color: COLORS.primary,
          width: innerWidth,
        });

        const nameBottom = text(vehicleName, MARGIN + 16, y + 28, {
          size: 15,
          bold: true,
          width: innerWidth,
        });

        text(vehicleMetadata, MARGIN + 16, nameBottom + 5, {
          size: 10,
          color: COLORS.textSecondary,
          width: innerWidth,
        });

        y += cardHeight + 18;
      };

      // ========================================
      // TABLE COLUMN CONFIGURATION
      // ========================================

      const columns = {
        description: {
          x: MARGIN + 12,
          width: contentWidth - 250,
        },

        quantity: {
          x: contentRight - 228,
          width: 40,
        },

        unitPrice: {
          x: contentRight - 180,
          width: 80,
        },

        subtotal: {
          x: contentRight - 94,
          width: 82,
        },
      };

      // ========================================
      // TABLE HEADER
      // ========================================

      const drawTableHeader = () => {
        doc.roundedRect(MARGIN, y, contentWidth, 30, 5).fill(COLORS.dark);

        const headerY = y + 9;

        const headerOptions = {
          size: 9,
          color: COLORS.white,
          bold: true,
        };

        text("Description", columns.description.x, headerY, {
          ...headerOptions,
          width: columns.description.width,
        });

        text("Qty", columns.quantity.x, headerY, {
          ...headerOptions,
          width: columns.quantity.width,
          align: "center",
        });

        text("Unit Price", columns.unitPrice.x, headerY, {
          ...headerOptions,
          width: columns.unitPrice.width,
          align: "right",
        });

        text("Amount", columns.subtotal.x, headerY, {
          ...headerOptions,
          width: columns.subtotal.width,
          align: "right",
        });

        y += 30;
      };

      // ========================================
      // TABLE ROW
      // ========================================

      const drawTableRow = (item: InvoiceItem, index: number) => {
        const itemType = itemTypeLabel(item.itemType);

        const nameHeight = textHeight(item.name, {
          size: 10,
          bold: true,
          width: columns.description.width,
        });

        const typeHeight = textHeight(itemType, {
          size: 8,
          width: columns.description.width,
        });

        const quantityHeight = textHeight(String(item.quantity), {
          size: 10,
          width: columns.quantity.width,
        });

        const priceHeight = textHeight(formatNumber(item.unitPrice), {
          size: 10,
          width: columns.unitPrice.width,
        });

        const amountHeight = textHeight(formatNumber(item.subtotal), {
          size: 10,
          bold: true,
          width: columns.subtotal.width,
        });

        const rowHeight = Math.max(
          42,
          nameHeight + typeHeight + 17,
          quantityHeight + 20,
          priceHeight + 20,
          amountHeight + 20,
        );

        // Continue table on the next page
        if (y + rowHeight > contentBottom) {
          newPage();
          drawTableHeader();
        }

        if (y + rowHeight > contentBottom) {
          throw new Error("Service item is too long for invoice page");
        }

        const rowBackground =
          index % 2 === 0 ? COLORS.white : COLORS.background;

        doc.rect(MARGIN, y, contentWidth, rowHeight).fill(rowBackground);

        // Service item name
        const nameBottom = text(item.name, columns.description.x, y + 8, {
          size: 10,
          bold: true,
          width: columns.description.width,
        });

        // Service item category
        text(itemType, columns.description.x, nameBottom + 2, {
          size: 8,
          color: COLORS.textSecondary,
          width: columns.description.width,
        });

        // Quantity
        text(String(item.quantity), columns.quantity.x, y + 12, {
          size: 10,
          width: columns.quantity.width,
          align: "center",
        });

        // Unit price
        text(formatNumber(item.unitPrice), columns.unitPrice.x, y + 12, {
          size: 10,
          width: columns.unitPrice.width,
          align: "right",
        });

        // Subtotal
        text(formatNumber(item.subtotal), columns.subtotal.x, y + 12, {
          size: 10,
          bold: true,
          width: columns.subtotal.width,
          align: "right",
        });

        y += rowHeight;

        divider(y);
      };

      // ========================================
      // SERVICE DETAILS
      // ========================================

      const drawServiceDetails = () => {
        ensureSpace(100);

        const headingBottom = text("Service Details", MARGIN, y, {
          size: 15,
          bold: true,
        });

        const descriptionBottom = text(
          "All amounts are in Indonesian Rupiah (IDR).",
          MARGIN,
          headingBottom + 3,
          {
            size: 9,
            color: COLORS.textSecondary,
          },
        );

        y = descriptionBottom + 9;

        drawTableHeader();

        if (data.items.length === 0) {
          text("No detailed service items recorded.", MARGIN + 12, y + 11, {
            size: 10,
            color: COLORS.textSecondary,
            width: contentWidth - 24,
          });

          y += 36;

          divider(y);
        } else {
          data.items.forEach((item, index) => {
            drawTableRow(item, index);
          });
        }

        y += 16;
      };

      // ========================================
      // PAYMENT TOTAL
      // ========================================

      const drawPaymentTotal = () => {
        const totalText = rupiah(data.finalTotal);

        const totalWidth = 258;

        const totalTextHeight = textHeight(totalText, {
          size: 24,
          bold: true,
          width: totalWidth,
        });

        const totalCardHeight = Math.max(66, totalTextHeight + 30);

        const subtotalHeight = data.items.length > 0 ? 24 : 0;

        ensureSpace(subtotalHeight + totalCardHeight + 16);

        if (data.items.length > 0) {
          const subtotal = data.items.reduce(
            (sum, item) => sum + Number(item.subtotal),
            0,
          );

          text("Items Subtotal", MARGIN, y, {
            size: 10,
            color: COLORS.textSecondary,
            width: contentWidth - 180,
            align: "right",
          });

          text(rupiah(subtotal), contentRight - 170, y, {
            size: 11,
            bold: true,
            width: 170,
            align: "right",
          });

          y += subtotalHeight;
        }

        // Official payment total
        doc
          .roundedRect(MARGIN, y, contentWidth, totalCardHeight, 8)
          .fill(COLORS.primarySoft);

        text("TOTAL PAID", MARGIN + 16, y + 16, {
          size: 12,
          bold: true,
          width: 180,
        });

        text("Payment completed", MARGIN + 16, y + 36, {
          size: 9,
          color: COLORS.textSecondary,
          width: 180,
        });

        text(
          totalText,
          contentRight - totalWidth - 16,

          y + (totalCardHeight - totalTextHeight) / 2,

          {
            size: 24,
            bold: true,
            color: COLORS.primary,
            width: totalWidth,
            align: "right",
          },
        );

        y += totalCardHeight + 16;
      };

      // ========================================
      // SERVICE NOTES
      // ========================================

      const drawServiceNotes = () => {
        const notes = data.finalNotes?.trim();

        if (!notes) return;

        const notesOptions = {
          size: 10,
          color: COLORS.textSecondary,
          width: contentWidth,
          lineGap: 3,
        };

        const titleHeight = textHeight("Service Notes", {
          size: 13,
          bold: true,
        });

        const notesHeight = textHeight(notes, notesOptions);

        const requiredHeight = titleHeight + notesHeight + 17;

        // Keep short notes in the remaining
        // space whenever possible.
        if (y + requiredHeight <= contentBottom) {
          const headingBottom = text("Service Notes", MARGIN, y, {
            size: 13,
            bold: true,
          });

          const notesBottom = text(
            notes,
            MARGIN,
            headingBottom + 6,
            notesOptions,
          );

          y = notesBottom + 11;

          return;
        }

        // Split long notes into smaller
        // blocks using measured text height.
        const words = notes.split(/\s+/);

        let remaining = words;

        let continued = false;

        while (remaining.length > 0) {
          ensureSpace(48);

          const heading = continued
            ? "Service Notes (Continued)"
            : "Service Notes";

          const headingBottom = text(heading, MARGIN, y, {
            size: 13,
            bold: true,
          });

          y = headingBottom + 6;

          const availableHeight = contentBottom - y - 8;

          let count = 0;

          let candidate = "";

          while (count < remaining.length) {
            const next = candidate
              ? `${candidate} ${remaining[count]}`
              : remaining[count];

            const height = textHeight(next, notesOptions);

            if (height > availableHeight) {
              break;
            }

            candidate = next;

            count++;
          }

          if (count === 0) {
            // A very long unbroken string
            // must not cause an infinite loop.
            if (continued) {
              throw new Error("Service notes exceed invoice page capacity");
            }

            newPage();

            continued = true;

            continue;
          }

          y = text(candidate, MARGIN, y, notesOptions) + 11;

          remaining = remaining.slice(count);

          if (remaining.length > 0) {
            newPage();

            continued = true;
          }
        }
      };

      // ========================================
      // THANK YOU MESSAGE
      // ========================================

      const drawThankYou = () => {
        const title = "Thank you for choosing MotoTrack.";

        const tagline = "Your ride, our priority.";

        const titleHeight = textHeight(title, {
          size: 11,
          bold: true,
        });

        const taglineHeight = textHeight(tagline, {
          size: 9,
        });

        const requiredHeight = 12 + titleHeight + 4 + taglineHeight;

        ensureSpace(requiredHeight);

        divider(y);

        y += 12;

        const titleBottom = text(title, MARGIN, y, {
          size: 11,
          bold: true,
          align: "center",
        });

        y = text(tagline, MARGIN, titleBottom + 4, {
          size: 9,
          color: COLORS.textSecondary,
          align: "center",
        });
      };

      // ========================================
      // FOOTER
      // ========================================

      const drawFooters = () => {
        const pages = doc.bufferedPageRange();

        for (let index = 0; index < pages.count; index++) {
          doc.switchToPage(pages.start + index);

          const footerY = doc.page.height - 44;

          divider(footerY - 9);

          const previousBottomMargin = doc.page.margins.bottom;

          // Prevent PDFKit from automatically
          // creating a page while drawing footer.
          doc.page.margins.bottom = 0;

          doc
            .font(FONT.regular)
            .fontSize(8)
            .fillColor(COLORS.textSecondary)
            .text("This is a digitally generated invoice.", MARGIN, footerY, {
              width: contentWidth - 90,
              lineBreak: false,
            });

          doc
            .font(FONT.regular)
            .fontSize(8)
            .fillColor(COLORS.textSecondary)
            .text(
              `Page ${index + 1} of ${pages.count}`,
              contentRight - 90,
              footerY,
              {
                width: 90,
                align: "right",
                lineBreak: false,
              },
            );

          doc.rect(0, doc.page.height - 5, pageWidth, 5).fill(COLORS.primary);

          doc.page.margins.bottom = previousBottomMargin;
        }
      };

      // ========================================
      // BUILD DOCUMENT
      // ========================================

      drawPageHeader();

      drawCustomerInformation();

      drawVehicleInformation();

      drawServiceDetails();

      drawPaymentTotal();

      drawServiceNotes();

      drawThankYou();

      drawFooters();

      doc.end();
    } catch (error) {
      doc.destroy();

      reject(error);
    }
  });
};
